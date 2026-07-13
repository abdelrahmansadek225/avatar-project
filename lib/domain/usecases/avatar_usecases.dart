import 'dart:typed_data';

import '../entities/city.dart';
import '../repositories/avatar_repository.dart';
import 'package:geolocator/geolocator.dart';

class GetCitiesUseCase {
  final AvatarRepository repository;
  GetCitiesUseCase(this.repository);
  Future<List<City>> execute(List<String> unlockedCityIds) =>
      repository.getCities(unlockedCityIds);
}

class GetUserProfileUseCase {
  final AvatarRepository repository;
  GetUserProfileUseCase(this.repository);
  Future<UserProfile> call() => repository.getUserProfile();
}

class GetLocationUseCase {
  final AvatarRepository repository;
  GetLocationUseCase(this.repository);
  Future<Position?> getCurrent() => repository.getCurrentLocation();
  Stream<Position> getStream() => repository.getLocationStream();
}

class CompleteTaskUseCase {
  final AvatarRepository repository;
  CompleteTaskUseCase(this.repository);
  Future<void> call(String cityId, String taskId) =>
      repository.saveTaskCompletion(cityId, taskId);
}

class UploadTaskPhotoUseCase {
  final AvatarRepository repository;
  UploadTaskPhotoUseCase(this.repository);

  Future<String> call({
    required String cityId,
    required String taskId,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) {
    return repository.uploadTaskPhoto(
      cityId: cityId,
      taskId: taskId,
      fileName: fileName,
      bytes: bytes,
      contentType: contentType,
    );
  }
}

class SaveUserProfileUseCase {
  final AvatarRepository repository;
  SaveUserProfileUseCase(this.repository);
  Future<void> call(UserProfile profile) => repository.saveUserProfile(profile);
}
