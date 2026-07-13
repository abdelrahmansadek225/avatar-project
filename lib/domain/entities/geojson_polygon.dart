import 'package:latlong2/latlong.dart';

class GeoJsonPolygon {
  final String nameEn;
  final String? nameAr;
  final List<List<LatLng>> coordinates;

  GeoJsonPolygon({
    required this.nameEn,
    this.nameAr,
    required this.coordinates,
  });

  factory GeoJsonPolygon.fromJson(Map<String, dynamic> json) {
    List<LatLng> parseRing(List ring) {
      return ring.map<LatLng>((point) {
        final p = point as List;
        return LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble());
      }).toList();
    }

    List<List<LatLng>> parseCoordinates(dynamic coords) {
      if (coords is! List || coords.isEmpty) return [];

      final first = coords[0];
      if (first is List &&
          first.isNotEmpty &&
          first[0] is List &&
          first[0][0] is List) {
        // MultiPolygon: List<Polygon>, Polygon: List<Ring>, Ring: List<[lng, lat]>.
        // Take each polygon's outer ring (index 0), ignore holes.
        return coords
            .map<List<LatLng>>(
                (polygon) => parseRing((polygon as List)[0] as List))
            .toList();
      } else {
        // Polygon: List<Ring>, Ring: List<[lng, lat]>.
        return coords
            .map<List<LatLng>>((ring) => parseRing(ring as List))
            .toList();
      }
    }

    return GeoJsonPolygon(
      nameEn: json['properties']['name_en'],
      nameAr: json['properties']
          ['name_ar'], // Assuming 'name_ar' might exist in some GeoJSONs
      coordinates: parseCoordinates(json['geometry']['coordinates']),
    );
  }
}
