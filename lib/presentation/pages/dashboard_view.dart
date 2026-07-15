import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:provider/provider.dart';

import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../providers/avatar_provider.dart';
import '../widgets/network_city_image.dart';
import 'city_details_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final Set<String> _prefetched = {};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final profile = provider.profile;
    final cities = provider.cities;
    final featuredCities = _featuredCities(provider);

    _precacheFirstImages(featuredCities);

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        backgroundColor: Color(0xB80A0E21),
        border: null,
        middle: Text('Dashboard', style: TextStyle(color: Colors.white)),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AvatarColors.darkBlue,
              Color(0xFF07111F),
              Color(0xFF16213C),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
            children: [
              _HeroPanel(
                name: profile?.displayName ?? 'Explorer',
                title: provider.selectedTitle.label,
                level: profile?.level ?? 1,
                xp: profile?.totalXP ?? 0,
                progress: provider.levelProgress,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _StatPanel(
                    icon: CupertinoIcons.location_solid,
                    value: '${profile?.unlockedCities.length ?? 0}',
                    label: 'Cities',
                  ),
                  const SizedBox(width: 10),
                  _StatPanel(
                    icon: CupertinoIcons.check_mark_circled_solid,
                    value: '${profile?.completedTasks.length ?? 0}',
                    label: 'Tasks',
                  ),
                  const SizedBox(width: 10),
                  _StatPanel(
                    icon: CupertinoIcons.star_fill,
                    value: '${profile?.earnedBadges.length ?? 0}',
                    label: 'Badges',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const _SectionHeader(title: 'Favorite City', action: 'Heart'),
              const SizedBox(height: 10),
              _FavoriteCityCard(
                city: provider.favoriteCity,
                onTap: provider.favoriteCity == null
                    ? null
                    : () =>
                        _openCity(context, provider, provider.favoriteCity!),
              ),
              const SizedBox(height: 16),
              _SectionHeader(
                title: 'Continue exploring',
                action:
                    '${profile?.unlockedCities.length ?? 0}/${cities.length}',
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 238,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: featuredCities.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final city = featuredCities[index];
                    return _CityFocusCard(
                      city: city,
                      unlocked: provider.isCityUnlocked(city.id),
                      onTap: () => _openCity(context, provider, city),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Next task', action: 'Today'),
              const SizedBox(height: 10),
              _NextTaskCard(provider: provider),
              const SizedBox(height: 16),
              const _SectionHeader(
                  title: 'Featured badges', action: 'Showcase'),
              const SizedBox(height: 10),
              _BadgeStrip(badges: provider.featuredBadges),
            ],
          ),
        ),
      ),
    );
  }

  List<City> _featuredCities(AvatarProvider provider) {
    final unlocked = provider.profile?.unlockedCities ?? const <String>[];
    final prioritized = [
      ...provider.cities.where((city) => unlocked.contains(city.id)),
      ...provider.cities.where((city) => !unlocked.contains(city.id)),
    ];
    return prioritized.take(8).toList();
  }

  void _precacheFirstImages(List<City> cities) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final city in cities.take(6)) {
        final url = city.displayImageUrl;
        if (!url.startsWith('assets/images/cities/') || !_prefetched.add(url)) {
          continue;
        }
        precacheImage(AssetImage(url), context);
      }
    });
  }

  void _openCity(
      BuildContext context, AvatarProvider provider, City city) async {
    final navigator = Navigator.of(context);
    await provider.enrichCity(city);
    final updatedCity = provider.cityById(city.id) ?? city;
    if (!context.mounted) return;
    navigator.push(
      CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: CityDetailsView(city: updatedCity, avatarProvider: provider),
        ),
      ),
    );
  }
}

class _FavoriteCityCard extends StatelessWidget {
  const _FavoriteCityCard({required this.city, required this.onTap});

  final City? city;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (city == null) {
      return const _InfoPanel(
        icon: CupertinoIcons.heart,
        title: 'No favorite city yet',
        subtitle: 'Tap a heart on any city to choose one.',
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 92,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AvatarColors.darkCard.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkCityImage(
              url: city!.displayImageUrl,
              fallbackAsset: city!.fallbackAssetPath,
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.76),
                    Colors.black.withValues(alpha: 0.18),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.heart_fill,
                      color: Colors.redAccent, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      city!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

class _HeroPanel extends StatelessWidget {
  final String name;
  final String title;
  final int level;
  final int xp;
  final double progress;

  const _HeroPanel({
    required this.name,
    required this.title,
    required this.level,
    required this.xp,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AvatarColors.gold.withValues(alpha: 0.2),
                  border: Border.all(color: AvatarColors.gold),
                ),
                child: const Icon(CupertinoIcons.compass_fill,
                    color: AvatarColors.gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AvatarColors.sand, fontSize: 13),
                    ),
                  ],
                ),
              ),
              _LevelBadge(level: level),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: AvatarColors.gold,
              backgroundColor: AvatarColors.darkSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$xp XP collected',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const ShapeDecoration(
        color: AvatarColors.gold,
        shape: StadiumBorder(),
      ),
      child: Text(
        'Lv.$level',
        style: const TextStyle(
          color: AvatarColors.darkBlue,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StatPanel extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatPanel({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AvatarColors.darkCard.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AvatarColors.gold, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: AvatarColors.sand, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;

  const _SectionHeader({required this.title, required this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Text(
          action,
          style: const TextStyle(color: AvatarColors.sand, fontSize: 12),
        ),
      ],
    );
  }
}

class _CityFocusCard extends StatelessWidget {
  final City city;
  final bool unlocked;
  final VoidCallback onTap;

  const _CityFocusCard({
    required this.city,
    required this.unlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 210,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkCityImage(
                url: city.displayImageUrl,
                fallbackAsset: city.fallbackAssetPath,
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.76),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _StatusPill(
                      text: unlocked ? 'Unlocked' : 'Locked',
                      color: unlocked ? Colors.green : AvatarColors.sand,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextTaskCard extends StatelessWidget {
  final AvatarProvider provider;

  const _NextTaskCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final city = provider.cities
        .where((city) => city.tasks.any((task) => !task.isCompleted))
        .cast<City?>()
        .firstOrNull;
    final task = city?.tasks
        .where((task) => !task.isCompleted)
        .cast<CityTask?>()
        .firstOrNull;

    if (city == null || task == null) {
      return const _InfoPanel(
        icon: CupertinoIcons.check_mark_circled_solid,
        title: 'All caught up',
        subtitle: 'New tasks will appear as more cities unlock.',
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: provider,
              child: CityDetailsView(city: city, avatarProvider: provider),
            ),
          ),
        );
      },
      child: _InfoPanel(
        icon: task.icon,
        title: task.title,
        subtitle: '${city.name} - +${task.reward.xp} XP',
      ),
    );
  }
}

class _BadgeStrip extends StatelessWidget {
  final List<Badge> badges;

  const _BadgeStrip({required this.badges});

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) {
      return const _InfoPanel(
        icon: CupertinoIcons.star,
        title: 'No featured badges yet',
        subtitle: 'Complete city tasks to start your showcase.',
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final badge in badges)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: badge.rarity.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: badge.rarity.color.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.star_fill,
                    size: 15, color: badge.rarity.color),
                const SizedBox(width: 6),
                Text(
                  badge.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AvatarColors.darkCard.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AvatarColors.gold.withValues(alpha: 0.14),
            ),
            child: Icon(icon, color: AvatarColors.gold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AvatarColors.sand, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
