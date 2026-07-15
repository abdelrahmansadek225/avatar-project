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

  factory GeoJsonPolygon.empty({String nameEn = ''}) {
    return GeoJsonPolygon(nameEn: nameEn, nameAr: null, coordinates: const []);
  }

  factory GeoJsonPolygon.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return GeoJsonPolygon.empty();
    }

    List<LatLng> parseRing(List ring, {int maxPoints = 64}) {
      if (ring.isEmpty) return const [];
      final step =
          ring.length <= maxPoints ? 1 : (ring.length / maxPoints).ceil();
      final points = <LatLng>[];
      for (var i = 0; i < ring.length; i += step) {
        final point = ring[i];
        if (point is! List || point.length < 2) continue;
        final lng = (point[0] as num?)?.toDouble();
        final lat = (point[1] as num?)?.toDouble();
        if (lat == null || lng == null) continue;
        points.add(LatLng(lat, lng));
      }
      if (points.length >= 3 && points.first != points.last) {
        points.add(points.first);
      }
      return points;
    }

    List<List<LatLng>> parseCoordinates(dynamic coords) {
      if (coords is! List || coords.isEmpty) return const [];

      final first = coords[0];
      if (first is List &&
          first.isNotEmpty &&
          first[0] is List &&
          first[0].isNotEmpty &&
          first[0][0] is List) {
        // MultiPolygon → outer ring of each polygon.
        return coords
            .whereType<List>()
            .where((polygon) => polygon.isNotEmpty && polygon[0] is List)
            .map<List<LatLng>>((polygon) => parseRing(polygon[0] as List))
            .where((ring) => ring.length >= 3)
            .toList();
      }

      if (first is List && first.isNotEmpty && first[0] is List) {
        // Polygon → rings.
        return coords
            .whereType<List>()
            .map<List<LatLng>>(parseRing)
            .where((ring) => ring.length >= 3)
            .toList();
      }

      // Bare ring: [[lng,lat], ...]
      if (first is List && first.isNotEmpty && first[0] is num) {
        final ring = parseRing(coords);
        return ring.length >= 3 ? [ring] : const [];
      }

      return const [];
    }

    final properties = json['properties'];
    final geometry = json['geometry'];

    // Full GeoJSON Feature
    if (geometry is Map) {
      final props = properties is Map
          ? Map<String, dynamic>.from(properties)
          : <String, dynamic>{};
      return GeoJsonPolygon(
        nameEn: (props['name_en'] as String?) ?? '',
        nameAr: props['name_ar'] as String?,
        coordinates: parseCoordinates(geometry['coordinates']),
      );
    }

    // Raw Polygon / MultiPolygon geometry object
    if (json['type'] is String && json.containsKey('coordinates')) {
      return GeoJsonPolygon(
        nameEn: '',
        coordinates: parseCoordinates(json['coordinates']),
      );
    }

    return GeoJsonPolygon.empty();
  }

  LatLng? get centroid {
    if (coordinates.isEmpty || coordinates.first.isEmpty) return null;
    final points = coordinates.first;
    final lat = points.fold<double>(0, (sum, p) => sum + p.latitude) /
        points.length;
    final lng = points.fold<double>(0, (sum, p) => sum + p.longitude) /
        points.length;
    return LatLng(lat, lng);
  }
}
