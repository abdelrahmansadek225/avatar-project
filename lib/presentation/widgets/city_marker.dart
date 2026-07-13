import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';

class CityMarker extends StatelessWidget {
  const CityMarker({
    super.key,
    required this.city,
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final City city;
  final UnlockStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 98,
        height: 86,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AvatarColors.darkCard.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? AvatarColors.gold : Colors.white.withValues(alpha: 0.15),
                  width: isSelected ? 2 : 0.5,
                ),
              ),
              child: Text(
                city.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? AvatarColors.gold : Colors.white,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
            CustomPaint(
              painter: _TrianglePainter(color: AvatarColors.darkCard.withValues(alpha: 0.85)),
              child: const SizedBox(width: 14, height: 7),
            ),
            Icon(CupertinoIcons.location_solid, color: status.color, size: 28),
          ],
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
