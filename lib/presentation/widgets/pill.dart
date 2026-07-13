import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/theme/avatar_colors.dart';

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.icon,
    required this.text,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final String text;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AvatarColors.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? AvatarColors.darkCard.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 16),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
