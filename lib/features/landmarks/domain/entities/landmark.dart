import 'package:culture_egypt/features/cities/domain/entities/city.dart';

class Landmark {
  const Landmark({
    required this.id,
    required this.name,
    required this.cityId,
    required this.cityName,
    required this.image,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.category = 'Tourist attraction',
  });

  final String id;
  final String name;
  final String cityId;
  final String cityName;
  final String image;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final String category;
}

abstract final class LandmarkCatalog {
  static List<Landmark> fromCities(Iterable<City> cities) {
    return List.unmodifiable(
      cities.expand((city) {
        final center = _cityCenters[city.id] ?? const (30.0444, 31.2357);
        final names = <String>{
          ...city.famousPlaces,
          ...city.touristAttractions,
        };
        return names.toList().asMap().entries.map((entry) {
          final offset = entry.key * 0.002;
          return Landmark(
            id: '${city.id}-${_slug(entry.value)}',
            name: entry.value,
            cityId: city.id,
            cityName: city.name,
            image: city.image,
            description:
                '${entry.value} is one of ${city.name}\'s defining places. '
                '${city.tourismInformation}',
            address: '${entry.value}, ${city.name}, Egypt',
            latitude: center.$1 + offset,
            longitude: center.$2 + offset,
          );
        });
      }),
    );
  }

  static String _slug(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  static const _cityCenters = <String, (double, double)>{
    'cairo': (30.0444, 31.2357),
    'alexandria': (31.2001, 29.9187),
    'giza': (30.0131, 31.2089),
    'luxor': (25.6872, 32.6396),
    'aswan': (24.0889, 32.8998),
    'hurghada': (27.2579, 33.8116),
    'sharm-el-sheikh': (27.9158, 34.3300),
    'port-said': (31.2653, 32.3019),
    'ismailia': (30.5965, 32.2715),
    'fayoum': (29.3084, 30.8428),
  };
}
