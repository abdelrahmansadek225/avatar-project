import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/city.dart';
import '../../domain/entities/geojson_polygon.dart';
import '../../domain/repositories/avatar_repository.dart';
import '../../domain/usecases/avatar_usecases.dart';

class AvatarProvider with ChangeNotifier {
  final GetCitiesUseCase getCitiesUseCase;
  final GetUserProfileUseCase getUserProfileUseCase;
  final GetLocationUseCase getLocationUseCase;
  final CompleteTaskUseCase completeTaskUseCase;
  final UploadTaskPhotoUseCase uploadTaskPhotoUseCase;
  final AvatarRepository repository;
  final ImagePicker _imagePicker = ImagePicker();

  AvatarProvider({
    required this.repository,
    required this.getCitiesUseCase,
    required this.getUserProfileUseCase,
    required this.getLocationUseCase,
    required this.completeTaskUseCase,
    required this.uploadTaskPhotoUseCase,
  });

  List<City> cities = [];
  List<ProfileFrame> frames = [];
  List<ProfileTitle> titles = [];
  UserProfile? profile;
  Position? currentLocation;
  StreamSubscription<Position>? _locationSubscription;
  final Set<String> _uploadingTaskIds = {};
  bool isLoading = true;
  bool isUploadingAvatar = false;
  Uint8List? localAvatarBytes;
  String? initError;

  Future<void> init() async {
    isLoading = true;
    initError = null;
    notifyListeners();

    try {
      await repository.init();

      try {
        profile = await getUserProfileUseCase
            .call()
            .timeout(const Duration(seconds: 4));
      } catch (error, stackTrace) {
        debugPrint('Failed to load user profile: $error');
        debugPrintStack(stackTrace: stackTrace);
        profile = null;
      }

      // Guarantees XP/unlocks work even if cloud profile fetch fails.
      profile ??= UserProfile(
        id: 'local',
        displayName: 'Explorer',
        avatarUrl: '',
        selectedFrameId: 'gold-1',
        selectedTitleId: 'novice-explorer',
        featuredBadgeIds: <String>[],
        earnedBadges: <String>[],
        unlockedFrames: <String>['gold-1'],
        unlockedCities: List<String>.from(UserProfile.starterUnlockedCities),
        completedTasks: <String>[],
        favoriteCities: <String>[],
        totalXP: 0,
        level: 1,
      );

      // Prefer Google / Firebase Auth photo when profile has no custom avatar.
      final authPhoto = FirebaseAuth.instance.currentUser?.photoURL;
      if ((profile!.avatarUrl.isEmpty) &&
          authPhoto != null &&
          authPhoto.isNotEmpty) {
        profile = profile!.copyWith(avatarUrl: authPhoto);
        unawaited(repository.saveUserProfile(profile!));
      }

      if (profile!.avatarUrl.startsWith('localavatar://')) {
        localAvatarBytes =
            await repository.loadLocalAvatarBytes(profile!.avatarUrl);
      }

      // Show profile / unlock counts immediately while cities load.
      notifyListeners();

      try {
        await _loadProfileAssets().timeout(const Duration(seconds: 3));
      } catch (error, stackTrace) {
        debugPrint('Failed to load frames/titles: $error');
        debugPrintStack(stackTrace: stackTrace);
      }

      cities = await getCitiesUseCase
          .execute(profile!.unlockedCities)
          .timeout(const Duration(seconds: 8));
      _hydrateTaskCompletionFromProfile();

      // Persist rewards locally; do not block UI on cloud sync.
      unawaited(_syncProfileRewards());
    } catch (error, stackTrace) {
      debugPrint('AvatarProvider.init failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      initError =
          'Could not load cities (${error.runtimeType}). Tap Cities → Retry.';
    } finally {
      isLoading = false;
      notifyListeners();
    }

    // Location + wiki after UI is ready — GPS can hang forever on emulators.
    unawaited(_finishOptionalStartup());
  }

  Future<void> _finishOptionalStartup() async {
    try {
      currentLocation = await getLocationUseCase
          .getCurrent()
          .timeout(const Duration(seconds: 5));
      await _unlockCitiesAtCurrentLocation();
      notifyListeners();
    } catch (_) {
      // Location access is optional until the user grants permission.
    }
    unawaited(_enrichAllCitiesInBackground());
  }

  void _hydrateTaskCompletionFromProfile() {
    final completed = profile?.completedTasks ?? const <String>[];
    if (completed.isEmpty) return;
    for (final city in cities) {
      for (final task in city.tasks) {
        if (completed.contains(task.id)) {
          task.isCompleted = true;
        }
      }
    }
  }

  Future<void> _enrichAllCitiesInBackground() async {
    const concurrency = 4;
    var hasChanges = false;
    final pending = List<City>.from(cities);
    final workers = List.generate(concurrency, (_) async {
      while (pending.isNotEmpty) {
        final city = pending.removeLast();
        try {
          final enriched = await repository.enrichCity(city);
          if (enriched == null) continue;
          final index = cities.indexWhere((item) => item.id == city.id);
          if (index == -1) continue;
          cities[index] = enriched;
          hasChanges = true;
        } catch (_) {
          // Keep going; a single city's image/summary failing shouldn't
          // stop the rest from loading.
        }
      }
    });
    await Future.wait(workers);
    if (hasChanges) notifyListeners();
  }

  void startLocationTracking() {
    _locationSubscription?.cancel();
    try {
      _locationSubscription = getLocationUseCase.getStream().listen((position) {
        currentLocation = position;
        _unlockCitiesAtCurrentLocation();
        notifyListeners();
      }, onError: (_) {
        // Location tracking is optional, so we keep the app running.
      });
    } catch (_) {
      // Ignore unsupported-location cases on web/desktop or missing permissions.
    }
  }

  UnlockStatus unlockStatus(City city) {
    if (profile?.unlockedCities.contains(city.id) ?? false) {
      return const UnlockStatus.unlocked();
    }

    if (currentLocation == null) {
      return const UnlockStatus.locked(double.infinity);
    }

    final currentLatLng =
        LatLng(currentLocation!.latitude, currentLocation!.longitude);
    if (_isPointInPolygon(currentLatLng, city.polygon)) {
      return const UnlockStatus.unlockable();
    }

    // Fallback when polygon data is empty/simplified: unlock near city center.
    final centerLat = city.latitude;
    final centerLng = city.longitude;
    if (centerLat != null && centerLng != null) {
      final meters = Geolocator.distanceBetween(
        currentLatLng.latitude,
        currentLatLng.longitude,
        centerLat,
        centerLng,
      );
      if (meters <= 45000) {
        return const UnlockStatus.unlockable();
      }
      return UnlockStatus.locked(meters);
    }

    return const UnlockStatus.locked(double.infinity);
  }

  bool isUploadingTask(String taskId) => _uploadingTaskIds.contains(taskId);

  Future<void> completeTask(City city, CityTask task) async {
    if (profile == null || task.isCompleted) return;
    if (profile!.completedTasks.contains(task.id)) {
      task.isCompleted = true;
      _setCityTaskCompleted(city.id, task.id);
      notifyListeners();
      return;
    }

    final needsPhoto = task.requiredPhotos > 0 || task.type == TaskType.photo;
    XFile? selectedImage;

    if (needsPhoto) {
      try {
        selectedImage = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 88,
          maxWidth: 2400,
        );
      } catch (error) {
        debugPrint('Camera pick failed, falling back to gallery: $error');
      }
      // Camera unavailable / cancelled — fall back to gallery.
      selectedImage ??= await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 2400,
      );
      if (selectedImage == null) {
        throw const PhotoPickCanceledException();
      }
    }

    _uploadingTaskIds.add(task.id);
    notifyListeners();

    try {
      String photoUrl = '';
      if (selectedImage != null) {
        try {
          final bytes = await selectedImage.readAsBytes();
          photoUrl = await uploadTaskPhotoUseCase.call(
            cityId: city.id,
            taskId: task.id,
            fileName: selectedImage.name.isNotEmpty
                ? selectedImage.name
                : '${task.id}.jpg',
            bytes: bytes,
            contentType: selectedImage.mimeType,
          );
        } catch (error, stackTrace) {
          // Still award XP locally when Storage is misconfigured/offline.
          debugPrint(
              'Task photo upload failed for ${city.id}/${task.id}: $error');
          debugPrintStack(stackTrace: stackTrace);
        }

        await repository.saveTaskPhotoCompletion(
          cityId: city.id,
          taskId: task.id,
          taskName: task.title,
          photoUrl: photoUrl,
          xpAwarded: task.reward.xp,
        );
      } else {
        await completeTaskUseCase.call(city.id, task.id);
      }

      await _markTaskCompleted(city, task);
    } catch (error, stackTrace) {
      debugPrint('Task completion failed for ${city.id}/${task.id}: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } finally {
      _uploadingTaskIds.remove(task.id);
      notifyListeners();
    }
  }

  Future<void> _markTaskCompleted(City city, CityTask task) async {
    if (profile == null) return;

    final alreadyCompleted = profile!.completedTasks.contains(task.id);
    final completedTasks = List<String>.from(profile!.completedTasks);
    if (!alreadyCompleted) {
      completedTasks.add(task.id);
    }
    final earnedBadges = List<String>.from(profile!.earnedBadges);
    final totalXP =
        alreadyCompleted ? profile!.totalXP : profile!.totalXP + task.reward.xp;
    final level = (totalXP ~/ 1000) + 1;
    final unlockedFrames = List<String>.from(profile!.unlockedFrames);

    task.isCompleted = true;
    _setCityTaskCompleted(city.id, task.id);

    final badgeId = task.reward.badgeId;
    if (badgeId != null && !earnedBadges.contains(badgeId)) {
      earnedBadges.add(badgeId);
    }

    final liveCity = cityById(city.id) ?? city;
    final completedInCity = liveCity.tasks
        .where((candidate) =>
            candidate.isCompleted || completedTasks.contains(candidate.id))
        .length;
    if (completedInCity == liveCity.tasks.length) {
      for (final badge in liveCity.badges) {
        if (!earnedBadges.contains(badge.id)) {
          earnedBadges.add(badge.id);
        }
      }
    }

    for (final frame in frames.where((frame) => frame.unlockXP <= totalXP)) {
      if (!unlockedFrames.contains(frame.id)) unlockedFrames.add(frame.id);
    }

    profile = profile!.copyWith(
      completedTasks: completedTasks,
      earnedBadges: earnedBadges,
      unlockedFrames: unlockedFrames,
      totalXP: totalXP,
      level: level,
    );
    await repository.saveUserProfile(profile!);
    notifyListeners();
  }

  void _setCityTaskCompleted(String cityId, String taskId) {
    final cityIndex = cities.indexWhere((item) => item.id == cityId);
    if (cityIndex == -1) return;
    for (final candidate in cities[cityIndex].tasks) {
      if (candidate.id == taskId) {
        candidate.isCompleted = true;
        return;
      }
    }
  }

  Future<void> unlockCity(City city) async {
    if (profile == null || profile!.unlockedCities.contains(city.id)) return;

    final unlockedCities = List<String>.from(profile!.unlockedCities)
      ..add(city.id);
    profile = profile!.copyWith(unlockedCities: unlockedCities);
    await repository.saveUserProfile(profile!);
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    String? selectedFrameId,
    String? selectedTitleId,
    List<String>? featuredBadgeIds,
  }) async {
    if (profile == null) return;

    profile = profile!.copyWith(
      displayName: displayName?.trim().isNotEmpty == true
          ? displayName!.trim()
          : profile!.displayName,
      avatarUrl: avatarUrl?.trim() ?? profile!.avatarUrl,
      selectedFrameId: selectedFrameId,
      selectedTitleId: selectedTitleId,
      featuredBadgeIds: featuredBadgeIds,
    );
    await repository.saveUserProfile(profile!);
    notifyListeners();
  }

  /// Opens camera or gallery, then saves the photo (Storage when available,
  /// otherwise local device storage so the demo still works).
  Future<void> updateAvatarPhoto({required ImageSource source}) async {
    if (profile == null || isUploadingAvatar) return;

    final XFile? selectedImage;
    try {
      selectedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        requestFullMetadata: false,
      );
    } catch (error, stackTrace) {
      debugPrint('Avatar pick failed ($source): $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
    if (selectedImage == null) {
      throw const PhotoPickCanceledException();
    }

    isUploadingAvatar = true;
    notifyListeners();
    try {
      final bytes = await selectedImage.readAsBytes();
      if (bytes.isEmpty) {
        throw Exception('Selected image was empty. Please try another photo.');
      }
      try {
        final photoUrl = await repository.uploadProfilePhoto(
          fileName: selectedImage.name.isNotEmpty
              ? selectedImage.name
              : 'avatar.jpg',
          bytes: bytes,
          contentType: selectedImage.mimeType,
        );
        localAvatarBytes = null;
        await updateProfile(avatarUrl: photoUrl);
      } catch (error, stackTrace) {
        // Storage may be disabled — keep a local avatar for the demo.
        debugPrint('Profile Storage upload failed, using local avatar: $error');
        debugPrintStack(stackTrace: stackTrace);
        final localUrl = await repository.saveLocalAvatarBytes(bytes);
        localAvatarBytes = bytes;
        await updateProfile(avatarUrl: localUrl);
      }
    } finally {
      isUploadingAvatar = false;
      notifyListeners();
    }
  }

  bool isCityUnlocked(String cityId) {
    return profile?.unlockedCities.contains(cityId) ?? false;
  }

  bool isFavorite(String cityId) {
    return profile?.favoriteCities.contains(cityId) ?? false;
  }

  City? get favoriteCity {
    final favorites = profile?.favoriteCities ?? const <String>[];
    if (favorites.isEmpty) return null;
    final favoriteId = favorites.first;
    return cityById(favoriteId);
  }

  Future<void> toggleFavorite(City city) async {
    if (profile == null) return;
    final favorites = isFavorite(city.id) ? <String>[] : <String>[city.id];
    profile = profile!.copyWith(favoriteCities: favorites);
    await repository.saveUserProfile(profile!);
    notifyListeners();
  }

  City? cityContaining(LatLng point) {
    for (final city in cities) {
      if (_isPointInPolygon(point, city.polygon)) {
        return city;
      }
    }
    return null;
  }

  City? cityById(String cityId) {
    for (final city in cities) {
      if (city.id == cityId) return city;
    }
    return null;
  }

  Future<void> enrichCity(City city) async {
    final enriched = await repository.enrichCity(city);
    if (enriched == null) return;

    final index = cities.indexWhere((item) => item.id == city.id);
    if (index == -1) return;

    cities[index] = enriched;
    notifyListeners();
  }

  Future<void> _unlockCitiesAtCurrentLocation() async {
    if (currentLocation == null || profile == null) return;

    final available =
        cities.where((city) => unlockStatus(city).isUnlockable).toList();
    for (final city in available) {
      await unlockCity(city);
    }
  }

  bool _isPointInPolygon(LatLng point, GeoJsonPolygon polygon) {
    if (polygon.coordinates.isEmpty) return false;

    for (final boundary in polygon.coordinates) {
      if (boundary.length < 3) continue;

      var inside = false;
      for (int i = 0, j = boundary.length - 1; i < boundary.length; j = i++) {
        if (((boundary[i].longitude > point.longitude) !=
                (boundary[j].longitude > point.longitude)) &&
            (point.latitude <
                (boundary[j].latitude - boundary[i].latitude) *
                        (point.longitude - boundary[i].longitude) /
                        (boundary[j].longitude - boundary[i].longitude) +
                    boundary[i].latitude)) {
          inside = !inside;
        }
      }

      if (inside) return true;
    }

    return false;
  }

  List<Badge> get earnedBadges {
    if (profile == null) return [];
    final allBadges = <Badge>[];
    for (final city in cities) {
      allBadges.addAll(city.badges);
    }
    return allBadges
        .where((badge) => profile!.earnedBadges.contains(badge.id))
        .toList();
  }

  List<Badge> get allBadges =>
      cities.expand((city) => city.badges).toList(growable: false);

  List<Badge> get featuredBadges {
    if (profile == null) return const [];
    final selected = profile!.featuredBadgeIds;
    if (selected.isEmpty) return earnedBadges.take(3).toList();
    return allBadges
        .where((badge) => selected.contains(badge.id))
        .take(3)
        .toList();
  }

  ProfileFrame get selectedFrame {
    return frames.firstWhere(
      (frame) => frame.id == profile?.selectedFrameId,
      orElse: () => frames.isNotEmpty
          ? frames.first
          : const ProfileFrame(
              id: 'gold-1',
              label: 'Gold 1',
              color: Color(0xFFFFC857),
              unlockXP: 0,
            ),
    );
  }

  ProfileTitle get selectedTitle {
    return titles.firstWhere(
      (title) => title.id == profile?.selectedTitleId,
      orElse: () => titles.isNotEmpty
          ? titles.first
          : const ProfileTitle(
              id: 'novice-explorer',
              label: 'Novice Explorer',
              requirement: 'Visit 1 city',
            ),
    );
  }

  List<ProfileFrame> get unlockedFrames {
    final ids = profile?.unlockedFrames ?? const <String>[];
    return frames.where((frame) => ids.contains(frame.id)).toList();
  }

  List<ProfileTitle> get unlockedTitles {
    if (profile == null) return const [];
    return titles.where(_isTitleUnlocked).toList();
  }

  double get levelProgress {
    if (profile == null) return 0;
    return math.min(1, (profile!.totalXP % 1000) / 1000);
  }

  int get nextLevelXP => 1000 - (profile?.totalXP ?? 0) % 1000;

  Future<void> _loadProfileAssets() async {
    final framesJson =
        json.decode(await rootBundle.loadString('assets/data/frames.json'))
            as List<dynamic>;
    frames = framesJson
        .map((item) => ProfileFrame.fromJson(item as Map<String, dynamic>))
        .toList();

    final titlesJson =
        json.decode(await rootBundle.loadString('assets/data/titles.json'))
            as List<dynamic>;
    titles = titlesJson
        .map((item) => ProfileTitle.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _syncProfileRewards() async {
    if (profile == null) return;
    final unlockedFrames = {
      'gold-1',
      ...profile!.unlockedFrames,
      ...frames
          .where((frame) => frame.unlockXP <= profile!.totalXP)
          .map((frame) => frame.id),
    }.toList();

    final selectedFrameId = unlockedFrames.contains(profile!.selectedFrameId)
        ? profile!.selectedFrameId
        : unlockedFrames.first;

    final selectedTitleId = _isTitleUnlockedByProfile(profile!.selectedTitleId)
        ? profile!.selectedTitleId
        : 'novice-explorer';

    profile = profile!.copyWith(
      unlockedFrames: unlockedFrames,
      selectedFrameId: selectedFrameId,
      selectedTitleId: selectedTitleId,
    );
    await repository.saveUserProfile(profile!);
  }

  bool _isTitleUnlocked(ProfileTitle title) =>
      _isTitleUnlockedByProfile(title.id);

  bool _isTitleUnlockedByProfile(String titleId) {
    if (profile == null) return false;
    if (titleId == 'novice-explorer') return true;
    if (titleId.contains('level-')) {
      final level = int.tryParse(titleId.split('-').last) ?? 1;
      return profile!.level >= level;
    }
    if (titleId.contains('badge')) return profile!.earnedBadges.isNotEmpty;
    if (titleId.contains('explorer')) return profile!.unlockedCities.isNotEmpty;
    return profile!.completedTasks.isNotEmpty;
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }
}

class ProfileFrame {
  final String id;
  final String label;
  final Color color;
  final int unlockXP;

  const ProfileFrame({
    required this.id,
    required this.label,
    required this.color,
    required this.unlockXP,
  });

  factory ProfileFrame.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    return ProfileFrame(
      id: id,
      label: _titleCase(id.replaceAll('-', ' ')),
      color: _hexColor(json['color'] as String?),
      unlockXP: (json['unlockXP'] ?? 0) as int,
    );
  }
}

class ProfileTitle {
  final String id;
  final String label;
  final String requirement;

  const ProfileTitle({
    required this.id,
    required this.label,
    required this.requirement,
  });

  factory ProfileTitle.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    return ProfileTitle(
      id: id,
      label: _titleCase(id.replaceAll('-', ' ')),
      requirement: (json['requirement'] as String?) ?? '',
    );
  }
}

String _titleCase(String value) {
  return value
      .split(' ')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

Color _hexColor(String? value) {
  if (value == null || !value.startsWith('#') || value.length != 7) {
    return const Color(0xFFFFC857);
  }
  return Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);
}

class PhotoPickCanceledException implements Exception {
  const PhotoPickCanceledException();

  @override
  String toString() => 'Photo selection was canceled.';
}
