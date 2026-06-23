import 'dart:convert';

import 'package:culture_egypt/features/cities/data/models/city_model.dart';
import 'package:flutter/services.dart';

abstract interface class CitiesLocalDataSource {
  Future<List<CityModel>> getCities();
}

class AssetCitiesLocalDataSource implements CitiesLocalDataSource {
  const AssetCitiesLocalDataSource({
    AssetBundle? assetBundle,
    this.assetPath = 'assets/data/cities.json',
  }) : _assetBundle = assetBundle;

  final AssetBundle? _assetBundle;
  final String assetPath;

  @override
  Future<List<CityModel>> getCities() async {
    final source = await (_assetBundle ?? rootBundle).loadString(assetPath);
    final decoded = jsonDecode(source);
    if (decoded is! List) {
      throw const FormatException('Cities asset must contain a JSON array.');
    }

    return List<CityModel>.unmodifiable(
      decoded.map((item) {
        if (item is! Map<String, Object?>) {
          throw const FormatException('Every city must be a JSON object.');
        }
        return CityModel.fromJson(item);
      }),
    );
  }
}
