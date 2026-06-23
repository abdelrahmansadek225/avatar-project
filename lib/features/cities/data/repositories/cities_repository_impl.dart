import 'package:culture_egypt/features/cities/data/datasources/cities_local_data_source.dart';
import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/domain/repositories/cities_repository.dart';

class CitiesRepositoryImpl implements CitiesRepository {
  const CitiesRepositoryImpl(this._localDataSource);

  final CitiesLocalDataSource _localDataSource;

  @override
  Future<List<City>> getCities() => _localDataSource.getCities();
}
