import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;
import '../../domain/entities/city.dart';
import 'glass_card.dart';

class BadgeCard extends StatelessWidget {
  const BadgeCard({super.key, required this.badge});

  final Badge badge;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderRadius: BorderRadius.circular(12.0),
      child: SizedBox(
        width: 120,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.star_fill, color: badge.rarity.color, size: 48),
            const SizedBox(height: 8),
            Text(badge.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 2),
            Text(badge.rarity.label,
                style: TextStyle(color: badge.rarity.color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
