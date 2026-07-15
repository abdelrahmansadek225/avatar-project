import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../providers/avatar_provider.dart';
import '../widgets/city_list_card.dart';
import '../widgets/journey_card.dart';
import '../widgets/network_city_image.dart';
import 'city_details_view.dart';

class CitiesView extends StatefulWidget {
  const CitiesView({super.key});
  @override
  State<CitiesView> createState() => _CitiesViewState();
}

class _CitiesViewState extends State<CitiesView> {
  String _query = '';
  int _layoutMode = 0;
  String? _selectedRegion;

  List<City> _filtered(AvatarProvider p) {
    final q = _query.trim().toLowerCase();
    return p.cities.where((city) {
      final matchRegion =
          _selectedRegion == null || city.region == _selectedRegion;
      final matchQuery = q.isEmpty || city.searchBlob.contains(q);
      return matchRegion && matchQuery;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final cities = _filtered(provider);
    final regions = provider.cities.map((c) => c.region).toSet().toList()
      ..sort();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AvatarColors.darkBlue.withAlpha(204),
        middle: const Text('Cities', style: TextStyle(color: Colors.white)),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(decoration: TextDecoration.none),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AvatarColors.darkBlue,
                Color(0xFF08111F),
                Color(0xFF0B1730)
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const JourneyCard(),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: CupertinoSearchTextField(
                                placeholder: 'Search city, task...',
                                onChanged: (v) => setState(() => _query = v),
                                backgroundColor: AvatarColors.darkCard
                                    .withValues(alpha: 0.9),
                                itemColor: AvatarColors.gold,
                                placeholderStyle:
                                    const TextStyle(color: AvatarColors.sand),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: AvatarColors.darkCard
                                    .withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: CupertinoSlidingSegmentedControl<int>(
                                groupValue: _layoutMode,
                                backgroundColor: Colors.transparent,
                                thumbColor: AvatarColors.gold,
                                children: const {
                                  0: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    child: Icon(
                                        CupertinoIcons.square_grid_2x2_fill,
                                        size: 16),
                                  ),
                                  1: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    child: Icon(CupertinoIcons.list_bullet,
                                        size: 16),
                                  ),
                                },
                                onValueChanged: (v) {
                                  if (v != null) {
                                    setState(() => _layoutMode = v);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _FilterChip(
                                  label: 'All',
                                  isSelected: _selectedRegion == null,
                                  onPressed: () =>
                                      setState(() => _selectedRegion = null)),
                              const SizedBox(width: 8),
                              for (final r in regions) ...[
                                _FilterChip(
                                    label: r,
                                    isSelected: _selectedRegion == r,
                                    onPressed: () => setState(() =>
                                        _selectedRegion =
                                            _selectedRegion == r ? null : r)),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.isLoading && provider.cities.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                else if (provider.initError != null && provider.cities.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              provider.initError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 16),
                            CupertinoButton.filled(
                              onPressed: () => provider.init(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (cities.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                        child: Text('No cities match.',
                            style: TextStyle(color: Colors.white70))),
                  )
                else if (_layoutMode == 0)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final columns = width >= 720 ? 3 : 2;
                        final itemWidth =
                            (width - (columns - 1) * 14) / columns;
                        final itemHeight =
                            (itemWidth * 1.55).clamp(300.0, 340.0);

                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            mainAxisExtent: itemHeight,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => _CityGridCard(
                              city: cities[i],
                              isFavorite: provider.isFavorite(cities[i].id),
                              onTap: () => _openCity(context, cities[i]),
                              onToggleFavorite: () =>
                                  provider.toggleFavorite(cities[i]),
                            ),
                            childCount: cities.length,
                          ),
                        );
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: CityListCard(city: cities[i]),
                        ),
                        childCount: cities.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openCity(BuildContext context, City city) {
    final provider = context.read<AvatarProvider>();
    unawaited(provider.enrichCity(city));
    Navigator.of(context).push(CupertinoPageRoute(
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: CityDetailsView(city: city, avatarProvider: provider),
      ),
    ));
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;
  const _FilterChip(
      {required this.label, required this.isSelected, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AvatarColors.gold.withValues(alpha: 0.85)
              : AvatarColors.darkCard.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected
                  ? AvatarColors.gold
                  : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(label,
            style: TextStyle(
              color: isSelected ? AvatarColors.darkBlue : Colors.white,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            )),
      ),
    );
  }
}

class _CityGridCard extends StatelessWidget {
  final City city;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  const _CityGridCard(
      {required this.city,
      required this.isFavorite,
      required this.onTap,
      required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    final xp = city.tasks.fold<int>(0, (t, task) => t + task.reward.xp);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AvatarColors.darkCard.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(22)),
                  child: NetworkCityImage(
                      url: city.displayImageUrl,
                      fallbackAsset: city.fallbackAssetPath,
                      height: 140,
                      width: double.infinity),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onToggleFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: AvatarColors.darkBlue.withValues(alpha: 0.55),
                          shape: BoxShape.circle),
                      child: Icon(
                          isFavorite
                              ? CupertinoIcons.heart_fill
                              : CupertinoIcons.heart,
                          color: isFavorite ? Colors.redAccent : Colors.white,
                          size: 18),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.none)),
                  const SizedBox(height: 2),
                  Text(city.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AvatarColors.sand,
                          fontSize: 11,
                          decoration: TextDecoration.none)),
                  const SizedBox(height: 8),
                  Text(city.wikiSummary ?? city.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.35,
                          decoration: TextDecoration.none)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _Pill(icon: CupertinoIcons.bolt_fill, label: '$xp XP'),
                      const SizedBox(width: 6),
                      _Pill(
                          icon: CupertinoIcons.check_mark_circled_solid,
                          label:
                              '${city.completedTasksCount}/${city.tasks.length}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
          color: AvatarColors.darkSurface.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: AvatarColors.gold),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
