import 'package:culture_egypt/features/activity/presentation/providers/activity_providers.dart';
import 'package:culture_egypt/features/cities/presentation/providers/cities_providers.dart';
import 'package:culture_egypt/features/landmarks/domain/entities/landmark.dart';
import 'package:culture_egypt/features/landmarks/presentation/screens/landmark_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cities = ref.watch(allCitiesProvider);
    final favoriteIds = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite places')),
      body: cities.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Favorites could not be loaded.')),
        data: (items) => favoriteIds.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) =>
              const Center(child: Text('Favorites could not be loaded.')),
          data: (ids) {
            final landmarks = LandmarkCatalog.fromCities(
              items,
            ).where((item) => ids.contains(item.id)).toList();
            if (landmarks.isEmpty) return const _EmptyFavorites();
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: landmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = landmarks[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      child: Text(item.name.characters.first),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(item.cityName),
                    trailing: IconButton(
                      tooltip: 'Remove from favorites',
                      onPressed: () =>
                          ref.read(favoritesProvider.notifier).toggle(item.id),
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: Colors.redAccent,
                      ),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LandmarkDetailsScreen(landmark: item),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_border_rounded, size: 68),
          SizedBox(height: 16),
          Text(
            'No favorite places yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8),
          Text('Open a landmark and tap the heart to save it.'),
        ],
      ),
    ),
  );
}
