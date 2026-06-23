import 'package:culture_egypt/features/cities/domain/entities/city.dart';

abstract interface class CitiesRepository {
  Future<List<City>> getCities();
}
