import 'package:culture_egypt/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:culture_egypt/features/auth/domain/repositories/auth_repository.dart';
import 'package:culture_egypt/features/auth/domain/usecases/login_usecase.dart';
import 'package:culture_egypt/features/auth/domain/usecases/register_usecase.dart';
import 'package:culture_egypt/features/culture/data/repositories/culture_repository_impl.dart';
import 'package:culture_egypt/features/culture/domain/repositories/culture_repository.dart';
import 'package:culture_egypt/features/culture/domain/usecases/get_featured_cities_usecase.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  if (getIt.isRegistered<AuthRepository>()) {
    return;
  }

  getIt
    ..registerLazySingleton<AuthRepository>(AuthRepositoryImpl.new)
    ..registerLazySingleton<CultureRepository>(CultureRepositoryImpl.new)
    ..registerFactory(() => LoginUseCase(getIt<AuthRepository>()))
    ..registerFactory(() => RegisterUseCase(getIt<AuthRepository>()))
    ..registerFactory(
      () => GetFeaturedCitiesUseCase(getIt<CultureRepository>()),
    );
}
