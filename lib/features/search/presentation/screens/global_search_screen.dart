import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/presentation/providers/cities_providers.dart';
import 'package:culture_egypt/features/cities/presentation/screens/city_details_screen.dart';
import 'package:culture_egypt/features/landmarks/domain/entities/landmark.dart';
import 'package:culture_egypt/features/landmarks/presentation/screens/landmark_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});
  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(allCitiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Search Egypt')),
      body: citiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Search is unavailable.')),
        data: (cities) {
          final normalized = query.trim().toLowerCase();
          final cityResults = normalized.isEmpty
              ? const <City>[]
              : cities
                    .where(
                      (city) =>
                          city.name.toLowerCase().contains(normalized) ||
                          city.shortDescription.toLowerCase().contains(
                            normalized,
                          ),
                    )
                    .toList();
          final allLandmarks = LandmarkCatalog.fromCities(cities);
          final landmarkResults = normalized.isEmpty
              ? const <Landmark>[]
              : allLandmarks
                    .where(
                      (item) =>
                          item.name.toLowerCase().contains(normalized) ||
                          item.cityName.toLowerCase().contains(normalized),
                    )
                    .toList();
          final attractions = landmarkResults
              .where(
                (item) => cities
                    .firstWhere((c) => c.id == item.cityId)
                    .touristAttractions
                    .contains(item.name),
              )
              .toList();

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              SearchBar(
                autoFocus: true,
                hintText: 'Cities, landmarks, attractions',
                leading: const Icon(Icons.travel_explore_rounded),
                onChanged: (value) => setState(() => query = value),
              ),
              const SizedBox(height: 28),
              if (normalized.isEmpty)
                const _SearchHint()
              else if (cityResults.isEmpty && landmarkResults.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No matching places found.'),
                  ),
                )
              else ...[
                _Category<City>(
                  title: 'Cities & governorates',
                  items: cityResults,
                  titleOf: (item) => item.name,
                  subtitleOf: (item) => item.shortDescription,
                  onTap: (item) => _push(CityDetailsScreen(city: item)),
                ),
                _Category<Landmark>(
                  title: 'Landmarks',
                  items: landmarkResults,
                  titleOf: (item) => item.name,
                  subtitleOf: (item) => item.cityName,
                  onTap: (item) => _push(LandmarkDetailsScreen(landmark: item)),
                ),
                _Category<Landmark>(
                  title: 'Tourist attractions',
                  items: attractions,
                  titleOf: (item) => item.name,
                  subtitleOf: (item) => item.cityName,
                  onTap: (item) => _push(LandmarkDetailsScreen(landmark: item)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

class _Category<T> extends StatelessWidget {
  const _Category({
    required this.title,
    required this.items,
    required this.titleOf,
    required this.subtitleOf,
    required this.onTap,
  });
  final String title;
  final List<T> items;
  final String Function(T) titleOf;
  final String Function(T) subtitleOf;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title (${items.length})',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...items
              .take(12)
              .map(
                (item) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: Text(titleOf(item)),
                    subtitle: Text(
                      subtitleOf(item),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onTap(item),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(36),
      child: Column(
        children: [
          Icon(Icons.search_rounded, size: 64),
          SizedBox(height: 14),
          Text('Search across all of Culture Egypt'),
        ],
      ),
    ),
  );
}
