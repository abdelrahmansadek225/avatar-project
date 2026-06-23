import 'package:culture_egypt/features/culture/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required super.name,
    required super.region,
    required super.summary,
    required super.history,
    required super.geography,
    required super.landmarks,
    required super.culture,
    required super.accentHex,
  });

  factory CityModel.fromJson(Map<String, Object?> json) {
    return CityModel(
      name: json['name'] as String,
      region: json['region'] as String,
      summary: json['summary'] as String,
      history: json['history'] as String,
      geography: json['geography'] as String,
      landmarks: List<String>.from(json['landmarks'] as List<Object?>),
      culture: List<String>.from(json['culture'] as List<Object?>),
      accentHex: json['accentHex'] as int,
    );
  }
}
