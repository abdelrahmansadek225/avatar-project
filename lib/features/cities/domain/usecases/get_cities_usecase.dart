import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/domain/repositories/cities_repository.dart';

class GetCitiesUseCase {
  const GetCitiesUseCase(this._repository);

  final CitiesRepository _repository;

  Future<List<City>> call() => _repository.getCities();
}
