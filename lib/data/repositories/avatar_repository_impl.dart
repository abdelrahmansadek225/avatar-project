import 'dart:async';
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
import '../city_images.dart';

class AvatarRepositoryImpl implements AvatarRepository {
  late SharedPreferences _prefs;
  Future<void>? _initFuture;
  final Map<String, _WikiCityData> _wikiCache = {};

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  @override
  Future<void> init() async {
    _initFuture ??= _init();
    return _initFuture!;
  }

  Future<void> _init() async {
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

  static const List<String> defaultUnlockedCities =
      UserProfile.starterUnlockedCities;

  /// Approximate governorate / city centers used when JSON lat/lng is missing.
  static const Map<String, List<double>> cityCenters = {
    'alexandria': [31.2001, 29.9187],
    'aswan': [24.0889, 32.8998],
    'asyut': [27.1809, 31.1837],
    'beheira': [31.0341, 30.4682],
    'beni-suef': [29.0661, 31.0994],
    'cairo': [30.0444, 31.2357],
    'dakahlia': [31.0409, 31.3785],
    'damietta': [31.4165, 31.8133],
    'faiyum': [29.3084, 30.8428],
    'gharbia': [30.7865, 31.0004],
    'giza': [30.0131, 31.2089],
    'ismailia': [30.5965, 32.2715],
    'kafr-el-sheikh': [31.1107, 30.9388],
    'luxor': [25.6872, 32.6396],
    'matrouh': [31.3543, 27.2373],
    'minya': [28.1099, 30.7503],
    'monufia': [30.5526, 31.0094],
    'new-valley': [25.4391, 30.5581],
    'north-sinai': [31.1316, 33.7984],
    'port-said': [31.2653, 32.3019],
    'qalyubiya': [30.4591, 31.1846],
    'qena': [26.1642, 32.7267],
    'red-sea': [27.2579, 33.8116],
    'sharqia': [30.5877, 31.5020],
    'sohag': [26.5569, 31.6948],
    'south-sinai': [28.2417, 33.6222],
    'suez': [29.9668, 32.5498],
    'dahab': [28.5091, 34.5136],
  };

  @override
  Future<List<City>> getCities(List<String> unlockedCityIds) async {
    // Use the slim asset (no MultiPolygon coordinates). The full
    // egypt_cities_data.json freezes the UI thread on emulators.
    final response =
        await rootBundle.loadString('assets/data/egypt_cities_lite.json');
    final List<dynamic> citiesJson = json.decode(response) as List<dynamic>;

    final cities = <City>[];
    for (final cityJson in citiesJson) {
      if (cityJson is! Map) continue;
      try {
        final map = Map<String, dynamic>.from(cityJson);
        final cityId = (map['id'] as String?) ?? '';
        if (cityId.isEmpty) continue;
        map['imageUrl'] = CityImages.assetPath(cityId);
        map.remove('wikiImageUrl');
        map['polygon'] ??= {
          'properties': {'name_en': map['name'] ?? cityId, 'name_ar': null},
          'geometry': {'type': 'Polygon', 'coordinates': []},
        };
        cities.add(_withMapPosition(City.fromJson(map)));
      } catch (_) {
        // Skip malformed city entries instead of failing the whole list.
      }
    }

    for (final city in cities) {
      for (final task in city.tasks) {
        task.isCompleted = _prefs.getBool(_taskKey(city.id, task.id)) ?? false;
      }
    }
    return cities;
  }

  City _withMapPosition(City city) {
    if (city.latitude != null && city.longitude != null) return city;

    final known = cityCenters[city.id];
    if (known != null && known.length >= 2) {
      return city.copyWith(latitude: known[0], longitude: known[1]);
    }

    final centroid = city.polygon.centroid;
    if (centroid != null) {
      return city.copyWith(
        latitude: centroid.latitude,
        longitude: centroid.longitude,
      );
    }

    return city;
  }

  @override
  Future<City?> enrichCity(City city) async {
    final wiki = await _fetchWikiData(city);
    if (wiki == null) return null;
    return city.copyWith(
      wikiSummary: wiki.summary,
      wikiSourceUrl: wiki.sourceUrl,
    );
  }

  @override
  Future<UserProfile> getUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    final userDoc = _userProfileDoc();

    // Prefer local cache first so a broken/disabled Firestore API cannot
    // block app startup (project currently reports Firestore PERMISSION_DENIED).
    final local = _readLocalProfile(user);
    if (local != null) return _withStarterUnlocks(local);

    if (userDoc != null) {
      try {
        final snapshot = await userDoc
            .get(const GetOptions(source: Source.cache))
            .timeout(const Duration(seconds: 2));
        final data = snapshot.data();
        if (data != null) {
          final profile = _withStarterUnlocks(UserProfile.fromJson(data));
          await _prefs.setString(_profileKey(), json.encode(profile.toJson()));
          return profile;
        }
      } catch (_) {
        // No cache / Firestore unavailable — fall through to defaults.
      }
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
      unlockedCities: List<String>.from(defaultUnlockedCities),
      completedTasks: <String>[],
      favoriteCities: <String>[],
      totalXP: 0,
      level: 1,
    );
  }

  UserProfile? _readLocalProfile(User? user) {
    final profileJson = _prefs.getString(_profileKey());
    if (profileJson == null) return null;
    try {
      var profile = UserProfile.fromJson(
          json.decode(profileJson) as Map<String, dynamic>);
      if (user != null &&
          (profile.displayName == 'Explorer' ||
              profile.displayName == 'Avatar User')) {
        profile = profile.copyWith(
          id: user.uid,
          displayName:
              user.displayName ?? user.email?.split('@').first ?? 'Explorer',
        );
      }
      return profile;
    } catch (_) {
      return null;
    }
  }

  UserProfile _withStarterUnlocks(UserProfile profile) {
    if (profile.unlockedCities.isNotEmpty) return profile;
    return profile.copyWith(
      unlockedCities: List<String>.from(defaultUnlockedCities),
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

    // Emulators without a mock location hang forever without a timeout.
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 4),
      ),
    );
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
  Future<String> uploadProfilePhoto({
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
    final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        'users/${user.uid}/avatar/${DateTime.now().millisecondsSinceEpoch}_$safeFileName';
    final metadata = SettableMetadata(
      contentType: contentType ?? _contentTypeForFileName(fileName),
      customMetadata: {'userId': user.uid, 'type': 'profile'},
    );
    final snapshot = await _storage.ref(path).putData(bytes, metadata);
    return snapshot.ref.getDownloadURL();
  }

  String _localAvatarKey() {
    final user = FirebaseAuth.instance.currentUser;
    return 'avatar_bytes_${user?.uid ?? 'guest'}';
  }

  @override
  Future<String> saveLocalAvatarBytes(Uint8List bytes) async {
    final user = FirebaseAuth.instance.currentUser;
    final id = user?.uid ?? 'guest';
    await _prefs.setString(_localAvatarKey(), base64Encode(bytes));
    return 'localavatar://$id';
  }

  @override
  Future<Uint8List?> loadLocalAvatarBytes(String avatarUrl) async {
    if (!avatarUrl.startsWith('localavatar://')) return null;
    final encoded = _prefs.getString(_localAvatarKey());
    if (encoded == null || encoded.isEmpty) return null;
    try {
      return base64Decode(encoded);
    } catch (_) {
      return null;
    }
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
    if (userDoc == null || photoUrl.isEmpty) return;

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
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 3));
    } catch (_) {
      // Completion is already stored locally; profile save will retry user data.
    }
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey(), json.encode(profile.toJson()));
    final userDoc = _userProfileDoc();
    if (userDoc == null) return;
    // Never block UX on Firestore — API may be disabled (PERMISSION_DENIED).
    unawaited(() async {
      try {
        await userDoc
            .set(profile.toJson(), SetOptions(merge: true))
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        // Keep local profile updates even when Firestore is offline/disabled.
      }
    }());
  }

  // ignore: unused_element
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
      'imageUrl': CityImages.assetPath('dahab'),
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

    final candidates = <String>[
      ...?_wikiTitleHints[city.id],
      city.name,
      '${city.name} Governorate',
      '${city.name}, Egypt',
    ];

    for (final candidate in candidates) {
      final data = await _fetchWikiSummary(candidate);
      if (data == null) continue;
      if (_normalize(data.title).contains(_normalize(candidate)) ||
          _normalize(candidate).contains(_normalize(data.title))) {
        _wikiCache[key] = data;
        return data;
      }
    }
    return null;
  }

  static const Map<String, List<String>> _wikiTitleHints = {
    'cairo': ['Cairo', 'Islamic Cairo'],
    'giza': ['Giza', 'Giza pyramid complex'],
    'alexandria': ['Alexandria', 'Bibliotheca Alexandrina'],
    'luxor': ['Luxor', 'Luxor Temple'],
    'aswan': ['Aswan', 'Philae'],
    'dahab': ['Dahab', 'Blue Hole (Red Sea)'],
    'red-sea': ['Hurghada', 'Red Sea Governorate'],
    'south-sinai': ['Sharm El Sheikh', 'South Sinai Governorate'],
    'matrouh': ['Mersa Matruh', 'Siwa Oasis'],
    'faiyum': ['Faiyum', 'Lake Qarun'],
    'port-said': ['Port Said'],
    'suez': ['Suez', 'Suez Canal'],
    'qena': ['Qena', 'Dendera Temple complex'],
    'new-valley': ['Kharga Oasis', 'New Valley Governorate'],
    'north-sinai': ['Arish', 'North Sinai Governorate'],
  };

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
          return _WikiCityData(
            title: (data['title'] as String?) ?? title,
            summary: extract,
            sourceUrl: sourceUrl,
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
  _WikiCityData(
      {required this.title, required this.summary, required this.sourceUrl});
}
