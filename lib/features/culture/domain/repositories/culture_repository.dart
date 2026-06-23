import 'package:culture_egypt/features/culture/domain/entities/city.dart';

abstract interface class CultureRepository {
  Future<List<City>> getFeaturedCities();
}
