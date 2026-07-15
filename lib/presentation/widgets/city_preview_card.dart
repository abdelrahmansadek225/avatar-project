import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../pages/city_details_view.dart';
import '../providers/avatar_provider.dart';
import 'glass_card.dart';
import 'network_city_image.dart';

class CityPreviewCard extends StatelessWidget {
  const CityPreviewCard({super.key, required this.city});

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
        child: SizedBox(
          height: 180,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: NetworkCityImage(
                  url: city.displayImageUrl,
                  fallbackAsset: city.fallbackAssetPath,
                  width: 130,
                  height: 180,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(city.nameAr,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.none)),
                          ),
                          const Icon(CupertinoIcons.camera_viewfinder, color: AvatarColors.sand, size: 16),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(city.region,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AvatarColors.sand, fontSize: 13, decoration: TextDecoration.none)),
                      const SizedBox(height: 6),
                      Text(city.wikiSummary ?? city.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.35, decoration: TextDecoration.none)),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(CupertinoIcons.location_solid, color: status.color, size: 13),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(status.description,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: status.color, fontSize: 12, fontWeight: FontWeight.w500, decoration: TextDecoration.none)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: status.isUnlockable ? () => provider.unlockCity(city) : null,
                        child: Container(
                          alignment: Alignment.center,
                          height: 36,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: status.isUnlockable
                                ? AvatarColors.gold
                                : AvatarColors.royalBlue.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: status.isUnlockable ? Colors.transparent : Colors.white.withValues(alpha: 0.1),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            status.isUnlocked ? 'View City' : status.isUnlockable ? 'Unlock City' : 'Locked',
                            style: TextStyle(
                              color: status.isUnlockable ? AvatarColors.darkBlue : AvatarColors.sand,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
