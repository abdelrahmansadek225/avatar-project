import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class EgyptBackground extends StatelessWidget {
  const EgyptBackground({required this.child, super.key});

  final Widget child;

  static const _imageUrl =
      'https://images.unsplash.com/photo-1539650116574-75c0c6d73f6e?auto=format&fit=crop&w=1800&q=80';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          _imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const _PaintedEgyptBackground(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.darkBlue.withValues(alpha: isDark ? 0.62 : 0.38),
                AppColors.darkBlue.withValues(alpha: isDark ? 0.94 : 0.76),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PaintedEgyptBackground extends StatelessWidget {
  const _PaintedEgyptBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.royalBlue, AppColors.darkBlue],
        ),
      ),
      child: CustomPaint(painter: _PyramidPainter()),
    );
  }
}

class _PyramidPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sandPaint = Paint()..color = AppColors.sand.withValues(alpha: 0.72);
    final goldPaint = Paint()..color = AppColors.gold.withValues(alpha: 0.82);
    final baseY = size.height * 0.76;

    Path pyramid(double left, double width, double height) {
      return Path()
        ..moveTo(left, baseY)
        ..lineTo(left + width / 2, baseY - height)
        ..lineTo(left + width, baseY)
        ..close();
    }

    canvas
      ..drawPath(pyramid(size.width * 0.10, size.width * 0.42, 180), sandPaint)
      ..drawPath(pyramid(size.width * 0.38, size.width * 0.46, 230), goldPaint)
      ..drawRect(
        Rect.fromLTWH(0, baseY, size.width, size.height - baseY),
        Paint()..color = AppColors.darkBlue.withValues(alpha: 0.62),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
