import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../pages/city_details_view.dart';
import '../providers/avatar_provider.dart';
import 'glass_card.dart';
import 'network_city_image.dart';

class CityListCard extends StatelessWidget {
  const CityListCard({super.key, required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final status = provider.unlockStatus(city);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: CityDetailsView(city: city, avatarProvider: provider),
          ),
        ),
      ),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(16.0),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: NetworkCityImage(
                  url: city.displayImageUrl,
                  fallbackAsset: city.fallbackAssetPath,
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.0),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.1), Colors.black.withValues(alpha: 0.65)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AvatarColors.gold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AvatarColors.gold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(CupertinoIcons.camera_fill, color: AvatarColors.gold, size: 12),
                              const SizedBox(width: 4),
                              Text('${city.completedTasksCount}/${city.tasks.length} shots',
                                  style: const TextStyle(color: AvatarColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const Spacer(),
                        _StatusPill(status: status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(city.nameAr,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, decoration: TextDecoration.none)),
                    const SizedBox(height: 3),
                    Text(city.name,
                        style: const TextStyle(color: AvatarColors.sand, fontSize: 14, fontWeight: FontWeight.w500, decoration: TextDecoration.none)),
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

class _StatusPill extends StatelessWidget {
  final UnlockStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.isUnlocked ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.lock_fill,
              color: status.color, size: 12),
          const SizedBox(width: 4),
          Text(status.description,
              style: TextStyle(color: status.color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
