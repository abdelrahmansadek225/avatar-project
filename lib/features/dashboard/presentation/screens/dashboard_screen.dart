import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';
import 'package:culture_egypt/features/activity/presentation/providers/activity_providers.dart';
import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/presentation/providers/cities_providers.dart';
import 'package:culture_egypt/features/cities/presentation/screens/city_details_screen.dart';
import 'package:culture_egypt/features/cities/presentation/widgets/city_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteCount = ref.watch(favoritesProvider).valueOrNull?.length ?? 0;
    final recent =
        ref.watch(recentlyViewedProvider).valueOrNull ?? const <RecentPlace>[];
    final explored = recent.map((item) => item.cityId).toSet().length;
    final cities = ref.watch(allCitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Your dashboard')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.darkBlue, AppColors.royalBlue],
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, Nour',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your next Egyptian story is waiting.',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.white70),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _Stat(
                            icon: Icons.favorite_rounded,
                            value: favoriteCount,
                            label: 'Favorites',
                          ),
                          const _Stat(
                            icon: Icons.check_circle_outline_rounded,
                            value: 12,
                            label: 'Visited',
                          ),
                          _Stat(
                            icon: Icons.map_outlined,
                            value: explored,
                            label: 'Cities explored',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Heading(
                        title: 'Recently viewed',
                        subtitle: recent.isEmpty
                            ? 'Places you open will appear here.'
                            : 'Continue where you left off.',
                      ),
                      const SizedBox(height: 14),
                      if (recent.isEmpty)
                        const _EmptyRecent()
                      else
                        SizedBox(
                          height: 126,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: recent.take(8).length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, index) =>
                                _RecentCard(item: recent[index]),
                          ),
                        ),
                      const SizedBox(height: 34),
                      const _Heading(
                        title: 'Recommended destinations',
                        subtitle:
                            'A hand-picked mix of iconic and quieter escapes.',
                      ),
                      const SizedBox(height: 14),
                      cities.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) =>
                            const Text('Recommendations are unavailable.'),
                        data: (items) =>
                            _Recommendations(cities: items.take(6).toList()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});
  final IconData icon;
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    width: 152,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.sand),
        const SizedBox(height: 10),
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 4),
      Text(subtitle),
    ],
  );
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.item});
  final RecentPlace item;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              item.type == 'city'
                  ? Icons.location_city_rounded
                  : Icons.place_rounded,
            ),
            const Spacer(),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    ),
  );
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();
  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(22),
      child: Row(
        children: [
          Icon(Icons.history_rounded),
          SizedBox(width: 12),
          Expanded(child: Text('Explore a city or landmark to begin.')),
        ],
      ),
    ),
  );
}

class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.cities});
  final List<City> cities;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth >= 760
          ? (constraints.maxWidth - 24) / 3
          : constraints.maxWidth >= 480
          ? (constraints.maxWidth - 12) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: cities.map((city) {
          return SizedBox(
            width: width,
            height: 210,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CityDetailsScreen(city: city),
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CityCover(city: city),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Text(
                        city.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    },
  );
}
