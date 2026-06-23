import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:flutter/material.dart';

class CityCover extends StatelessWidget {
  const CityCover({
    required this.city,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    super.key,
  });

  final City city;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      city.image,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stackTrace) => _FallbackCover(city: city),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    final icon = switch (city.id) {
      'alexandria' || 'port-said' => Icons.sailing_rounded,
      'hurghada' || 'sharm-el-sheikh' => Icons.scuba_diving_rounded,
      'luxor' || 'aswan' => Icons.account_balance_rounded,
      'fayoum' => Icons.water_rounded,
      _ => Icons.location_city_rounded,
    };

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.royalBlue, AppColors.darkBlue, AppColors.deepGold],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -28,
            bottom: -40,
            child: Icon(
              icon,
              size: 190,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Center(child: Icon(icon, size: 58, color: AppColors.sand)),
        ],
      ),
    );
  }
}
