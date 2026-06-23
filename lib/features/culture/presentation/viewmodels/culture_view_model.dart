import 'package:culture_egypt/core/di/service_locator.dart';
import 'package:culture_egypt/features/culture/domain/entities/city.dart';
import 'package:culture_egypt/features/culture/domain/usecases/get_featured_cities_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cultureViewModelProvider =
    StateNotifierProvider<CultureViewModel, CultureState>((ref) {
      return CultureViewModel(getIt<GetFeaturedCitiesUseCase>())..load();
    });

class CultureState {
  const CultureState({
    this.isLoading = true,
    this.cities = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final List<City> cities;
  final String? errorMessage;

  CultureState copyWith({
    bool? isLoading,
    List<City>? cities,
    String? errorMessage,
  }) {
    return CultureState(
      isLoading: isLoading ?? this.isLoading,
      cities: cities ?? this.cities,
      errorMessage: errorMessage,
    );
  }
}

class CultureViewModel extends StateNotifier<CultureState> {
  CultureViewModel(this._getFeaturedCitiesUseCase)
    : super(const CultureState());

  final GetFeaturedCitiesUseCase _getFeaturedCitiesUseCase;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final cities = await _getFeaturedCitiesUseCase();
      state = state.copyWith(isLoading: false, cities: cities);
    } on Exception catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }
}
