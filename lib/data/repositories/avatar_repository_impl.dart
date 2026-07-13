import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/city.dart';
import '../../domain/repositories/avatar_repository.dart';

class AvatarRepositoryImpl implements AvatarRepository {
  late SharedPreferences _prefs;
  final Map<String, _WikiCityData> _wikiCache = {};

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String _normalize(String input) =>
      input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  String _profileKey() {
    final user = FirebaseAuth.instance.currentUser;
    return 'userProfile_${user?.uid ?? 'guest'}';
  }

  String _taskKey(String cityId, String taskId) {
    final user = FirebaseAuth.instance.currentUser;
    return 'task_${user?.uid ?? 'guest'}_${cityId}_$taskId';
  }

  DocumentReference<Map<String, dynamic>>? _userProfileDoc() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid);
  }

  @override
  Future<List<City>> getCities(List<String> unlockedCityIds) async {
    final response =
        await rootBundle.loadString('assets/data/egypt_cities_data.json');
    final List<dynamic> citiesJson = json.decode(response) as List<dynamic>;

    final geoResponse =
        await rootBundle.loadString('assets/data/egypt_governorates.json');
    final Map<String, dynamic> geoData =
        json.decode(geoResponse) as Map<String, dynamic>;
    final List<dynamic> features = geoData['features'] as List<dynamic>;

    final emptyFeature = <String, dynamic>{
      'properties': {'name_en': '', 'name_ar': null},
      'geometry': {'type': 'Polygon', 'coordinates': []},
    };

    final featuresByKey = <String, dynamic>{
      for (final f in features)
        _normalize(
            (f['properties'] as Map<String, dynamic>)['name_en'] as String): f,
    };

    final cityMaps = citiesJson
        .map((cityJson) =>
            Map<String, dynamic>.from(cityJson as Map<String, dynamic>))
        .toList();

    _ensureDahabCity(cityMaps);

    final cities = cityMaps.map((cityJson) {
      final map = Map<String, dynamic>.from(cityJson);
      final cityId = map['id'] as String;
      map['imageUrl'] = _cityAssetPath(cityId);
      map['polygon'] = featuresByKey[_normalize(cityId)] ??
          featuresByKey[_normalize(map['name'] as String)] ??
          emptyFeature;
      return City.fromJson(map);
    }).toList();

    for (final city in cities) {
      for (final task in city.tasks) {
        task.isCompleted = _prefs.getBool(_taskKey(city.id, task.id)) ?? false;
      }
    }
    return cities;
  }

  @override
  Future<City?> enrichCity(City city) async {
    final wiki = await _fetchWikiData(city);
    if (wiki == null) return null;
    return city.copyWith(
      wikiSummary: wiki.summary,
      wikiSourceUrl: wiki.sourceUrl,
      wikiImageUrl: wiki.imageUrl,
      imageUrl: wiki.imageUrl ?? city.imageUrl,
    );
  }

  @override
  Future<UserProfile> getUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    final userDoc = _userProfileDoc();

    if (userDoc != null) {
      try {
        final snapshot = await userDoc.get();
        final data = snapshot.data();
        if (data != null) {
          final profile = UserProfile.fromJson(data);
          await _prefs.setString(_profileKey(), json.encode(profile.toJson()));
          return profile;
        }
      } catch (_) {
        // Local profile remains the offline fallback.
      }
    }

    final profileJson = _prefs.getString(_profileKey());

    if (profileJson != null) {
      final profile = UserProfile.fromJson(
          json.decode(profileJson) as Map<String, dynamic>);
      if (user != null &&
          (profile.displayName == 'Explorer' ||
              profile.displayName == 'Avatar User')) {
        return profile.copyWith(
          id: user.uid,
          displayName:
              user.displayName ?? user.email?.split('@').first ?? 'Explorer',
        );
      }
      return profile;
    }

    // Default profile: pre-unlock some photogenic starter cities
    return UserProfile(
      id: user?.uid ?? 'guest',
      displayName:
          user?.displayName ?? user?.email?.split('@').first ?? 'Explorer',
      avatarUrl: user?.photoURL ?? '',
      selectedFrameId: 'gold-1',
      selectedTitleId: 'novice-explorer',
      featuredBadgeIds: <String>[],
      earnedBadges: <String>[],
      unlockedFrames: <String>['gold-1'],
      unlockedCities: <String>[
        'cairo',
        'alexandria',
        'giza',
        'luxor',
        'aswan',
        'dahab',
        'sharm-el-sheikh',
        'hurghada',
        'siwa',
        'faiyum',
      ],
      completedTasks: <String>[],
      favoriteCities: <String>[],
      totalXP: 0,
      level: 1,
    );
  }

  @override
  Future<Position?> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services disabled.');

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permission denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permanently denied.');
    }

    return Geolocator.getCurrentPosition();
  }

  @override
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best, distanceFilter: 10),
    );
  }

  @override
  Future<void> saveTaskCompletion(String cityId, String taskId) async {
    await _prefs.setBool(_taskKey(cityId, taskId), true);
  }

  @override
  Future<String> uploadTaskPhoto({
    required String cityId,
    required String taskId,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'authentication-required',
        message: 'Authentication required. Please sign in before uploading.',
      );
    }
    final userId = user.uid;
    final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        'users/$userId/uploadedPhotos/$taskId/${DateTime.now().millisecondsSinceEpoch}_$safeFileName';
    final metadata = SettableMetadata(
      contentType: contentType ?? _contentTypeForFileName(fileName),
      customMetadata: {
        'cityId': cityId,
        'taskId': taskId,
        'userId': userId,
      },
    );

    final snapshot = await _storage.ref(path).putData(bytes, metadata);
    return snapshot.ref.getDownloadURL();
  }

  @override
  Future<void> saveTaskPhotoCompletion({
    required String cityId,
    required String taskId,
    required String taskName,
    required String photoUrl,
    required int xpAwarded,
  }) async {
    await saveTaskCompletion(cityId, taskId);

    final userDoc = _userProfileDoc();
    if (userDoc == null) return;

    try {
      await userDoc.collection('uploadedPhotos').doc(taskId).set({
        'cityId': cityId,
        'taskId': taskId,
        'taskName': taskName,
        'photoUrl': photoUrl,
        'imageUrl': photoUrl,
        'xpEarned': xpAwarded,
        'xpAwarded': xpAwarded,
        'uploadedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Completion is already stored locally; profile save will retry user data.
    }
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey(), json.encode(profile.toJson()));
    final userDoc = _userProfileDoc();
    if (userDoc == null) return;
    try {
      await userDoc.set(profile.toJson(), SetOptions(merge: true));
    } catch (_) {
      // Keep local profile updates even when Firestore is temporarily offline.
    }
  }

  void _ensureDahabCity(List<Map<String, dynamic>> cities) {
    if (cities.any((city) => city['id'] == 'dahab')) return;

    final southSinai = cities.firstWhere(
      (city) => city['id'] == 'south-sinai',
      orElse: () => const <String, dynamic>{},
    );
    final polygon = southSinai['polygon'] ??
        {
          'type': 'Polygon',
          'coordinates': const [],
        };

    cities.add({
      'id': 'dahab',
      'name': 'Dahab',
      'nameAr': 'Dahab',
      'region': 'South Sinai',
      'description':
          'Dahab is a Red Sea town in South Sinai known for Blue Hole, Laguna Beach, coral reefs, and desert adventures.',
      'history':
          'Dahab grew from a Bedouin fishing settlement into one of South Sinai\'s best known diving, windsurfing, and desert exploration destinations.',
      'population': '15,000+',
      'founded': 'Bedouin settlement',
      'latitude': 28.5091,
      'longitude': 34.5136,
      'imageUrl': _cityAssetPath('dahab'),
      'tasks': [
        {
          'id': 'dahab-task-1',
          'title': 'Visit Blue Hole',
          'description': 'Visit the Blue Hole area and upload a memory photo.',
          'type': 'checkIn',
          'requiredPhotos': 1,
          'locationHint': 'Blue Hole',
          'reward': {'xp': 100, 'badgeId': 'dahab-explorer'},
        },
        {
          'id': 'dahab-task-2',
          'title': 'Memory Photo at Blue Hole',
          'description': 'Upload a photo that captures your Blue Hole memory.',
          'type': 'photo',
          'requiredPhotos': 1,
          'locationHint': 'Blue Hole',
          'reward': {'xp': 150},
        },
        {
          'id': 'dahab-task-3',
          'title': 'Visit Laguna Beach',
          'description':
              'Explore Laguna Beach and upload a photo from the shore.',
          'type': 'explore',
          'requiredPhotos': 1,
          'locationHint': 'Laguna Beach',
          'reward': {'xp': 120},
        },
        {
          'id': 'dahab-task-4',
          'title': 'Desert Exploration',
          'description': 'Document a desert exploration experience near Dahab.',
          'type': 'explore',
          'requiredPhotos': 1,
          'locationHint': 'Dahab desert',
          'reward': {'xp': 180},
        },
        {
          'id': 'dahab-task-5',
          'title': 'Knowledge Quiz about Dahab',
          'description':
              'Complete the Dahab knowledge challenge and upload proof of completion.',
          'type': 'challenge',
          'requiredPhotos': 1,
          'locationHint': 'In app',
          'reward': {'xp': 200, 'badgeId': 'dahab-master'},
        },
      ],
      'badges': [
        {
          'id': 'dahab-explorer',
          'name': 'Dahab Explorer',
          'description': 'Awarded for beginning your Dahab journey.',
          'rarity': 'common',
          'cityId': 'dahab',
        },
        {
          'id': 'dahab-master',
          'name': 'Dahab Master',
          'description': 'Awarded for completing Dahab exploration tasks.',
          'rarity': 'rare',
          'cityId': 'dahab',
        },
      ],
      'polygon': polygon,
      'properties': {'name_en': 'Dahab'},
    });
  }

  String _cityAssetPath(String cityId) => 'assets/images/cities/$cityId.jpg';

  String _contentTypeForFileName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  // ────────────────── Wikipedia enrichment ──────────────────
  Future<_WikiCityData?> _fetchWikiData(City city) async {
    final key = _normalize(city.name);
    if (_wikiCache.containsKey(key)) return _wikiCache[key];

    for (final candidate in [
      city.name,
      '${city.name} Governorate',
      '${city.name}, Egypt'
    ]) {
      final data = await _fetchWikiSummary(candidate);
      if (data != null) {
        if (_normalize(data.title).contains(_normalize(candidate)) ||
            _normalize(candidate).contains(_normalize(data.title))) {
          _wikiCache[key] = data;
          return data;
        }
      }
    }
    return null;
  }

  Future<_WikiCityData?> _fetchWikiSummary(String title) async {
    final uri = Uri.https('en.wikipedia.org',
        '/api/rest_v1/page/summary/${Uri.encodeComponent(title)}');
    try {
      final response =
          await http.get(uri, headers: const {'accept': 'application/json'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final extract = (data['extract'] as String?)?.trim();
        if (extract != null && extract.isNotEmpty) {
          final desktop =
              (data['content_urls'] as Map<String, dynamic>?)?['desktop'];
          final sourceUrl = desktop is Map<String, dynamic>
              ? desktop['page'] as String?
              : null;
          final imageUrl = (data['thumbnail']
              as Map<String, dynamic>?)?['source'] as String?;
          return _WikiCityData(
            title: (data['title'] as String?) ?? title,
            summary: extract,
            sourceUrl: sourceUrl,
            imageUrl: imageUrl,
          );
        }
      }
    } catch (_) {}
    return null;
  }
}

class _WikiCityData {
  final String title;
  final String summary;
  final String? sourceUrl;
  final String? imageUrl;
  _WikiCityData(
      {required this.title,
      required this.summary,
      required this.sourceUrl,
      required this.imageUrl});
}
