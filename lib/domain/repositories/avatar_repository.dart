import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import '../entities/city.dart';

abstract class AvatarRepository {
  Future<void> init();
  Future<List<City>> getCities(List<String> unlockedCityIds);
  Future<City?> enrichCity(City city);
  Future<UserProfile> getUserProfile();
  Future<Position?> getCurrentLocation();
  Stream<Position> getLocationStream();
  Future<void> saveTaskCompletion(String cityId, String taskId);
  Future<String> uploadTaskPhoto({
    required String cityId,
    required String taskId,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  });
  Future<String> uploadProfilePhoto({
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  });
  /// Persists avatar bytes locally when Firebase Storage is unavailable.
  /// Returns a `localavatar://` URL that the UI can resolve.
  Future<String> saveLocalAvatarBytes(Uint8List bytes);
  Future<Uint8List?> loadLocalAvatarBytes(String avatarUrl);
  Future<void> saveTaskPhotoCompletion({
    required String cityId,
    required String taskId,
    required String taskName,
    required String photoUrl,
    required int xpAwarded,
  });

  Future<void> saveUserProfile(UserProfile profile);
}
