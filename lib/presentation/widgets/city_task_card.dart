import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import 'glass_card.dart';

class CityTaskCard extends StatelessWidget {
  final CityTask task;
  final VoidCallback onComplete;
  final bool isCompleting;

  const CityTaskCard({
    super.key,
    required this.task,
    required this.onComplete,
    this.isCompleting = false,
  });

  String get _photoSpecs {
    return switch (task.type) {
      TaskType.photo => '50mm • f/2.8 • ISO 100',
      TaskType.explore => 'Scout GPS • Focus Manual',
      TaskType.challenge => 'Tripod • Long Exposure • f/8.0',
      TaskType.checkIn => 'Location Logged • Compass Lock',
    };
  }

  String get _categoryLabel {
    return switch (task.type) {
      TaskType.photo => 'CREATIVE BRIEF',
      TaskType.explore => 'FIELD EXPEDITION',
      TaskType.challenge => 'CHRONICLE CHALLENGE',
      TaskType.checkIn => 'LOCATION SCOUT',
    };
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.05), width: 0.5),
          borderRadius: BorderRadius.circular(16.0),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AvatarColors.royalBlue.withValues(alpha: 0.4),
                    border: Border.all(
                        color: AvatarColors.gold.withValues(alpha: 0.4),
                        width: 1.5),
                  ),
                  child: Center(
                      child:
                          Icon(task.icon, color: AvatarColors.gold, size: 20)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_categoryLabel,
                          style: const TextStyle(
                              color: AvatarColors.sand,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8)),
                      const SizedBox(height: 2),
                      Text(task.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(task.description,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.slider_horizontal_3,
                      color: AvatarColors.sand, size: 12),
                  const SizedBox(width: 6),
                  Text(_photoSpecs,
                      style: const TextStyle(
                          color: AvatarColors.sand,
                          fontSize: 11,
                          fontWeight: FontWeight.w500)),
                  const Spacer(),
                  if (task.locationHint.isNotEmpty) ...[
                    const Icon(CupertinoIcons.location_solid,
                        color: AvatarColors.sand, size: 12),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(task.locationHint,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _RewardPill(
                    icon: CupertinoIcons.bolt_fill,
                    label: '+${task.reward.xp} XP'),
                if (task.reward.badgeId != null) ...[
                  const SizedBox(width: 8),
                  const _RewardPill(
                      icon: CupertinoIcons.star_fill, label: 'Badge'),
                ],
                const Spacer(),
                if (!task.isCompleted)
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(36, 36),
                    onPressed: isCompleting ? null : onComplete,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AvatarColors.gold,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: AvatarColors.gold.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isCompleting)
                            const CupertinoActivityIndicator(
                                color: AvatarColors.darkBlue, radius: 7)
                          else
                            const Icon(CupertinoIcons.photo_fill,
                                color: AvatarColors.darkBlue, size: 14),
                          const SizedBox(width: 6),
                          Text(
                              isCompleting
                                  ? 'UPLOADING'
                                  : task.requiredPhotos > 0 ||
                                          task.type == TaskType.photo
                                      ? 'TAKE PHOTO'
                                      : 'COMPLETE',
                              style: const TextStyle(
                                  color: AvatarColors.darkBlue,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 0.5)),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.green.withValues(alpha: 0.4),
                          width: 0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.checkmark_alt,
                            color: Colors.green, size: 12),
                        SizedBox(width: 4),
                        Text('DONE',
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.5)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _RewardPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AvatarColors.darkSurface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AvatarColors.sand, size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: AvatarColors.sand,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
