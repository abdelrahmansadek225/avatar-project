import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../providers/avatar_provider.dart';
import '../widgets/city_marker.dart';
import '../widgets/city_preview_card.dart';
import '../widgets/pill.dart';

class MapHomeView extends StatefulWidget {
  const MapHomeView({super.key});
  @override
  State<MapHomeView> createState() => _MapHomeViewState();
}

class _MapHomeViewState extends State<MapHomeView> {
  City? selectedCity;
  final mapController = MapController();
  final Map<String, LatLng> _centerCache = {};

  LatLng _cityCenter(City city) {
    return _centerCache.putIfAbsent(city.id, () {
      if (city.latitude != null && city.longitude != null) {
        return LatLng(city.latitude!, city.longitude!);
      }
      final points = city.polygon.coordinates.isNotEmpty
          ? city.polygon.coordinates.first
          : const <LatLng>[];
      if (points.isEmpty) return const LatLng(26.8206, 30.8025);
      final lat =
          points.fold<double>(0, (s, p) => s + p.latitude) / points.length;
      final lng =
          points.fold<double>(0, (s, p) => s + p.longitude) / points.length;
      return LatLng(lat, lng);
    });
  }

  Future<void> _selectCity(AvatarProvider provider, City city,
      {double zoom = 7.2}) async {
    setState(() => selectedCity = city);
    mapController.move(_cityCenter(city), zoom);
    unawaited(provider.enrichCity(city).then((_) {
      if (!mounted) return;
      final updated = provider.cityById(city.id);
      if (updated != null && selectedCity?.id == city.id) {
        setState(() => selectedCity = updated);
      }
    }));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final currentLocation = provider.currentLocation;

    final statuses = <String, UnlockStatus>{
      for (final city in provider.cities) city.id: provider.unlockStatus(city),
    };

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AvatarColors.darkBlue.withAlpha(204),
        middle: const Text('Map', style: TextStyle(color: Colors.white)),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            if (currentLocation != null) {
              mapController.move(
                  LatLng(currentLocation.latitude, currentLocation.longitude),
                  7.0);
            } else {
              provider.startLocationTracking();
            }
          },
          child: const Icon(CupertinoIcons.location_fill,
              color: AvatarColors.gold),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: const LatLng(26.8206, 30.8025),
                  initialZoom: 5.4,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (_, point) {
                    final tapped = provider.cityContaining(point);
                    if (tapped != null) {
                      _selectCity(provider, tapped, zoom: 7.0);
                    } else {
                      setState(() => selectedCity = null);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://cartodb-basemaps-a.global.ssl.fastly.net/light_all/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.avatar',
                    tileBuilder: (context, widget, tile) => ColorFiltered(
                      colorFilter: ColorFilter.mode(
                          AvatarColors.darkBlue.withAlpha(148),
                          BlendMode.srcATop),
                      child: widget,
                    ),
                  ),
                  PolygonLayer(
                    polygons: [
                      for (final city in provider.cities)
                        for (final ring in city.polygon.coordinates)
                          if (ring.length >= 3)
                            Polygon(
                              points: ring,
                              color: statuses[city.id]!
                                  .color
                                  .withValues(alpha: 0.18),
                              borderColor: statuses[city.id]!
                                  .color
                                  .withValues(alpha: 0.7),
                              borderStrokeWidth: 1.6,
                            ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      for (final city in provider.cities)
                        if (city.hasMapPosition)
                          Marker(
                            width: 110,
                            height: 90,
                            point: _cityCenter(city),
                            child: CityMarker(
                              city: city,
                              status: statuses[city.id]!,
                              isSelected: selectedCity?.id == city.id,
                              onTap: () => _selectCity(provider, city),
                            ),
                          ),
                      if (currentLocation != null)
                        Marker(
                          width: 50,
                          height: 50,
                          point: LatLng(currentLocation.latitude,
                              currentLocation.longitude),
                          child: const Center(
                            child: Icon(CupertinoIcons.location_solid,
                                color: Colors.cyanAccent, size: 26),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Pill(
                        icon: CupertinoIcons.location_solid,
                        text: provider.isLoading && provider.cities.isEmpty
                            ? 'Loading cities…'
                            : '${provider.profile?.unlockedCities.length ?? 0}/${provider.cities.length} unlocked',
                      ),
                      const Spacer(),
                      if (provider.initError != null && provider.cities.isEmpty)
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => provider.init(),
                          child: const Pill(
                            icon: CupertinoIcons.refresh,
                            text: 'Retry',
                            foregroundColor: AvatarColors.gold,
                          ),
                        )
                      else if (currentLocation != null)
                        const Pill(
                          icon: CupertinoIcons.location_fill,
                          text: 'Live',
                          foregroundColor: Colors.cyanAccent,
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: selectedCity == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey(selectedCity!.id),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: CityPreviewCard(city: selectedCity!),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
