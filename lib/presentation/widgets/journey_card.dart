import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/avatar_colors.dart';
import '../providers/avatar_provider.dart';
import 'glass_card.dart';

class JourneyCard extends StatelessWidget {
  const JourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final profile = provider.profile;

    if (profile == null) return const SizedBox.shrink();

    return GlassCard(
      borderRadius: BorderRadius.circular(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Welcome, ${profile.displayName}!',
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: const ShapeDecoration(color: AvatarColors.gold, shape: StadiumBorder()),
                child: Text('Lv.${profile.level}',
                    style: const TextStyle(color: AvatarColors.darkBlue, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${profile.unlockedCities.length} cities unlocked  •  ${profile.completedTasks.length} tasks done',
            style: const TextStyle(color: AvatarColors.sand, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: provider.levelProgress,
              color: AvatarColors.gold,
              backgroundColor: AvatarColors.darkSurface.withValues(alpha: 0.7),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('${profile.totalXP} XP', style: const TextStyle(color: AvatarColors.sand, fontSize: 12)),
              const Spacer(),
              Text('${provider.nextLevelXP} XP to next level', style: const TextStyle(color: AvatarColors.sand, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
