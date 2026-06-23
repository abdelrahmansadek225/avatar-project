import 'package:culture_egypt/features/cities/domain/entities/city.dart';

class SearchCitiesUseCase {
  const SearchCitiesUseCase();

  List<City> call(List<City> cities, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return cities;

    return List<City>.unmodifiable(
      cities.where((city) {
        return city.name.toLowerCase().contains(normalizedQuery) ||
            city.shortDescription.toLowerCase().contains(normalizedQuery) ||
            city.famousPlaces.any(
              (place) => place.toLowerCase().contains(normalizedQuery),
            );
      }),
    );
  }
}
