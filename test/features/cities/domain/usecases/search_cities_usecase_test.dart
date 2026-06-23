import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/domain/usecases/search_cities_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const useCase = SearchCitiesUseCase();
  const cities = [
    City(
      id: 'cairo',
      name: 'Cairo',
      image: 'cairo.jpg',
      shortDescription: 'Egyptian capital on the Nile',
      history: 'History',
      geography: 'Geography',
      famousPlaces: ['Khan el-Khalili'],
      tourismInformation: 'Information',
    ),
    City(
      id: 'luxor',
      name: 'Luxor',
      image: 'luxor.jpg',
      shortDescription: 'Ancient Thebes',
      history: 'History',
      geography: 'Geography',
      famousPlaces: ['Valley of the Kings'],
      tourismInformation: 'Information',
    ),
  ];

  test('searches by city name without matching case', () {
    expect(useCase(cities, 'CAI').single.name, 'Cairo');
  });

  test('searches by a famous place', () {
    expect(useCase(cities, 'valley').single.name, 'Luxor');
  });

  test('returns all cities for a blank query', () {
    expect(useCase(cities, '  '), same(cities));
  });
}
