import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/domain/usecases/get_cities_usecase.dart';
import 'package:culture_egypt/features/cities/domain/usecases/search_cities_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CitiesViewMode { grid, list }

class CitiesState {
  const CitiesState({
    this.isLoading = true,
    this.cities = const [],
    this.visibleCities = const [],
    this.query = '',
    this.viewMode = CitiesViewMode.grid,
    this.errorMessage,
  });

  final bool isLoading;
  final List<City> cities;
  final List<City> visibleCities;
  final String query;
  final CitiesViewMode viewMode;
  final String? errorMessage;

  CitiesState copyWith({
    bool? isLoading,
    List<City>? cities,
    List<City>? visibleCities,
    String? query,
    CitiesViewMode? viewMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CitiesState(
      isLoading: isLoading ?? this.isLoading,
      cities: cities ?? this.cities,
      visibleCities: visibleCities ?? this.visibleCities,
      query: query ?? this.query,
      viewMode: viewMode ?? this.viewMode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class CitiesViewModel extends StateNotifier<CitiesState> {
  CitiesViewModel(this._getCities, this._searchCities)
    : super(const CitiesState());

  final GetCitiesUseCase _getCities;
  final SearchCitiesUseCase _searchCities;

  Future<void> loadCities() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final cities = await _getCities();
      state = state.copyWith(
        isLoading: false,
        cities: cities,
        visibleCities: _searchCities(cities, state.query),
      );
    } on Object {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Cities could not be loaded. Please try again.',
      );
    }
  }

  void search(String query) {
    state = state.copyWith(
      query: query,
      visibleCities: _searchCities(state.cities, query),
    );
  }

  void clearSearch() => search('');

  void setViewMode(CitiesViewMode viewMode) {
    state = state.copyWith(viewMode: viewMode);
  }
}
