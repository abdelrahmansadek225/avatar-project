import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/presentation/widgets/city_cover.dart';
import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';
import 'package:culture_egypt/features/activity/presentation/providers/activity_providers.dart';
import 'package:culture_egypt/features/landmarks/domain/entities/landmark.dart';
import 'package:culture_egypt/features/landmarks/presentation/screens/landmark_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CityDetailsScreen extends ConsumerStatefulWidget {
  const CityDetailsScreen({required this.city, super.key});

  final City city;

  @override
  ConsumerState<CityDetailsScreen> createState() => _CityDetailsScreenState();
}

class _CityDetailsScreenState extends ConsumerState<CityDetailsScreen> {
  City get city => widget.city;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(recentlyViewedProvider.notifier)
          .record(
            RecentPlace(
              id: city.id,
              type: 'city',
              title: city.name,
              subtitle: 'City & governorate guide',
              image: city.image,
              cityId: city.id,
              viewedAt: DateTime.now(),
            ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 360,
            pinned: true,
            foregroundColor: Colors.white,
            backgroundColor: AppColors.darkBlue,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 18),
              title: Text(
                city.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(blurRadius: 12, color: Colors.black54)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'city-cover-${city.id}',
                    child: CityCover(city: city),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.45, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city.shortDescription,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _DetailSection(
                        icon: Icons.history_edu_rounded,
                        title: 'History',
                        child: Text(city.history),
                      ),
                      _DetailSection(
                        icon: Icons.public_rounded,
                        title: 'Geography',
                        child: Text(city.geography),
                      ),
                      _DetailSection(
                        icon: Icons.groups_rounded,
                        title: 'Population',
                        child: Text(city.population),
                      ),
                      _DetailSection(
                        icon: Icons.account_balance_rounded,
                        title: 'Famous places',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final place in city.famousPlaces)
                              ActionChip(
                                avatar: const Icon(
                                  Icons.place_rounded,
                                  size: 17,
                                ),
                                label: Text(place),
                                onPressed: () => _openLandmark(place),
                              ),
                          ],
                        ),
                      ),
                      _DetailSection(
                        icon: Icons.luggage_rounded,
                        title: 'Tourism information',
                        child: Text(city.tourismInformation),
                      ),
                      if (city.touristAttractions.isNotEmpty)
                        _DetailSection(
                          icon: Icons.attractions_rounded,
                          title: 'Tourist attractions',
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: city.touristAttractions
                                .map(
                                  (place) => ActionChip(
                                    label: Text(place),
                                    onPressed: () => _openLandmark(place),
                                  ),
                                )
                                .toList(),
                          ),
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

  void _openLandmark(String name) {
    final landmark = LandmarkCatalog.fromCities([
      city,
    ]).firstWhere((item) => item.name == name);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LandmarkDetailsScreen(landmark: landmark),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: Icon(icon, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DefaultTextStyle.merge(
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
