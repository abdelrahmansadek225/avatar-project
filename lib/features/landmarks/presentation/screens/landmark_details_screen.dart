import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';
import 'package:culture_egypt/features/activity/presentation/providers/activity_providers.dart';
import 'package:culture_egypt/features/landmarks/domain/entities/landmark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class LandmarkDetailsScreen extends ConsumerStatefulWidget {
  const LandmarkDetailsScreen({required this.landmark, super.key});

  final Landmark landmark;

  @override
  ConsumerState<LandmarkDetailsScreen> createState() =>
      _LandmarkDetailsScreenState();
}

class _LandmarkDetailsScreenState extends ConsumerState<LandmarkDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(recentlyViewedProvider.notifier)
          .record(
            RecentPlace(
              id: widget.landmark.id,
              type: 'landmark',
              title: widget.landmark.name,
              subtitle: widget.landmark.cityName,
              image: widget.landmark.image,
              cityId: widget.landmark.cityId,
              viewedAt: DateTime.now(),
            ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final landmark = widget.landmark;
    final favorites =
        ref.watch(favoritesProvider).valueOrNull ?? const <String>{};
    final isFavorite = favorites.contains(landmark.id);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 330,
            pinned: true,
            foregroundColor: Colors.white,
            backgroundColor: AppColors.darkBlue,
            actions: [
              IconButton.filledTonal(
                tooltip: isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(landmark.id),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? Colors.redAccent : null,
                ),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                landmark.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(blurRadius: 12, color: Colors.black87)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    landmark.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.royalBlue, AppColors.darkBlue],
                        ),
                      ),
                      child: Icon(
                        Icons.account_balance_rounded,
                        size: 84,
                        color: AppColors.sand,
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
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
                      Chip(
                        avatar: const Icon(Icons.place_rounded, size: 18),
                        label: Text(
                          '${landmark.category} · ${landmark.cityName}',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        landmark.description,
                        style: theme.textTheme.titleLarge?.copyWith(
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _LocationRow(
                                icon: Icons.location_on_outlined,
                                text: landmark.address,
                              ),
                              _LocationRow(
                                icon: Icons.my_location_rounded,
                                text:
                                    '${landmark.latitude.toStringAsFixed(5)}, '
                                    '${landmark.longitude.toStringAsFixed(5)}',
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _openMap,
                                icon: const Icon(Icons.map_outlined),
                                label: const Text('Open in Google Maps'),
                              ),
                            ],
                          ),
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

  Future<void> _openMap() async {
    final item = widget.landmark;
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${item.latitude},${item.longitude}',
    });
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Maps could not be opened.')),
      );
    }
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
