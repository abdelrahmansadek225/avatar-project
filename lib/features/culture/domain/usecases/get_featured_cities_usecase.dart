import 'package:culture_egypt/features/culture/domain/entities/city.dart';
import 'package:culture_egypt/features/culture/domain/repositories/culture_repository.dart';

class GetFeaturedCitiesUseCase {
  const GetFeaturedCitiesUseCase(this._repository);

  final CultureRepository _repository;

  Future<List<City>> call() {
    return _repository.getFeaturedCities();
  }
}
