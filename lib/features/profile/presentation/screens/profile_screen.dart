import 'package:culture_egypt/features/activity/presentation/providers/activity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteCount = ref.watch(favoritesProvider).valueOrNull?.length ?? 0;
    final recent = ref.watch(recentlyViewedProvider).valueOrNull ?? const [];
    final explored = recent.map((item) => item.cityId).toSet().length;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 54,
                  child: Icon(Icons.person_rounded, size: 58),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nour Hassan',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text('nour.hassan@example.com'),
                const SizedBox(height: 4),
                const Chip(
                  avatar: Icon(Icons.public_rounded, size: 18),
                  label: Text('Egypt'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: _Stat(label: 'Favorites', value: favoriteCount),
              ),
              const SizedBox(width: 10),
              const Expanded(child: _Stat(label: 'Visited', value: 12)),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(label: 'Explored', value: explored),
              ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => _notice(context, 'Edit Profile'),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Profile'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _notice(context, 'Settings'),
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _notice(BuildContext context, String feature) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$feature uses local profile data in this sprint.'),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: Column(
        children: [
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    ),
  );
}
