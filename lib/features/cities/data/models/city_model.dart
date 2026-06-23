import 'package:culture_egypt/features/cities/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required super.id,
    required super.name,
    required super.image,
    required super.shortDescription,
    required super.history,
    required super.geography,
    required super.famousPlaces,
    required super.tourismInformation,
    super.population,
    super.touristAttractions,
  });

  factory CityModel.fromJson(Map<String, Object?> json) {
    return CityModel(
      id: _readString(json, 'id'),
      name: _readString(json, 'name'),
      image: _readString(json, 'image'),
      shortDescription: _readString(json, 'shortDescription'),
      history: _readString(json, 'history'),
      geography: _readString(json, 'geography'),
      famousPlaces: _readStringList(json, 'famousPlaces'),
      tourismInformation: _readString(json, 'tourismInformation'),
      population: _readOptionalString(
        json,
        'population',
        fallback: 'Population data unavailable',
      ),
      touristAttractions: json.containsKey('touristAttractions')
          ? _readStringList(json, 'touristAttractions')
          : _readStringList(json, 'famousPlaces'),
    );
  }

  static String _readString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('City field "$key" must be a non-empty string.');
    }
    return value;
  }

  static List<String> _readStringList(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! List || value.any((item) => item is! String)) {
      throw FormatException('City field "$key" must be a string list.');
    }
    return List<String>.unmodifiable(value.cast<String>());
  }

  static String _readOptionalString(
    Map<String, Object?> json,
    String key, {
    required String fallback,
  }) {
    final value = json[key];
    return value is String && value.trim().isNotEmpty ? value : fallback;
  }
}
