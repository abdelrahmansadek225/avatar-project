import 'package:culture_egypt/features/culture/domain/entities/city.dart';
import 'package:flutter/material.dart';

class CityCard extends StatelessWidget {
  const CityCard({required this.city, super.key});

  final City city;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = Color(city.accentHex);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 118,
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.95),
                    colorScheme.primary.withValues(alpha: 0.92),
                  ],
                ),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  city.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.region,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(city.summary),
                  const SizedBox(height: 16),
                  _InfoRow(icon: Icons.history_edu_rounded, text: city.history),
                  const SizedBox(height: 10),
                  _InfoRow(icon: Icons.terrain_rounded, text: city.geography),
                  const SizedBox(height: 16),
                  _TagWrap(items: city.landmarks),
                  const SizedBox(height: 10),
                  _TagWrap(items: city.culture, outlined: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class _TagWrap extends StatelessWidget {
  const _TagWrap({required this.items, this.outlined = false});

  final List<String> items;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          Chip(
            label: Text(item),
            visualDensity: VisualDensity.compact,
            backgroundColor: outlined
                ? Colors.transparent
                : colorScheme.secondaryContainer,
            side: BorderSide(
              color: outlined
                  ? colorScheme.outlineVariant
                  : colorScheme.secondaryContainer,
            ),
          ),
      ],
    );
  }
}
