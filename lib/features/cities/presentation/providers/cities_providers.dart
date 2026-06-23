import 'package:culture_egypt/features/cities/data/datasources/cities_local_data_source.dart';
import 'package:culture_egypt/features/cities/data/repositories/cities_repository_impl.dart';
import 'package:culture_egypt/features/cities/domain/repositories/cities_repository.dart';
import 'package:culture_egypt/features/cities/domain/usecases/get_cities_usecase.dart';
import 'package:culture_egypt/features/cities/domain/usecases/search_cities_usecase.dart';
import 'package:culture_egypt/features/cities/presentation/viewmodels/cities_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final citiesLocalDataSourceProvider = Provider<CitiesLocalDataSource>(
  (ref) => const AssetCitiesLocalDataSource(),
);

final citiesRepositoryProvider = Provider<CitiesRepository>(
  (ref) => CitiesRepositoryImpl(ref.watch(citiesLocalDataSourceProvider)),
);

final getCitiesUseCaseProvider = Provider<GetCitiesUseCase>(
  (ref) => GetCitiesUseCase(ref.watch(citiesRepositoryProvider)),
);

final searchCitiesUseCaseProvider = Provider<SearchCitiesUseCase>(
  (ref) => const SearchCitiesUseCase(),
);

final allCitiesProvider = FutureProvider((ref) {
  return ref.watch(citiesRepositoryProvider).getCities();
});

final citiesViewModelProvider =
    StateNotifierProvider.autoDispose<CitiesViewModel, CitiesState>((ref) {
      return CitiesViewModel(
        ref.watch(getCitiesUseCaseProvider),
        ref.watch(searchCitiesUseCaseProvider),
      )..loadCities();
    });
