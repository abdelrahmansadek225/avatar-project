import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../providers/avatar_provider.dart';
import '../widgets/city_task_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/network_city_image.dart';

class CityDetailsView extends StatelessWidget {
  final City city;
  final AvatarProvider? avatarProvider;

  const CityDetailsView({super.key, required this.city, this.avatarProvider});

  @override
  Widget build(BuildContext context) {
    final watchedProvider = context.watch<AvatarProvider>();
    final provider = avatarProvider ?? watchedProvider;
    // Always read live city in case it was enriched since this view opened
    final liveCity = provider.cityById(city.id) ?? city;
    final isCityUnlocked =
        provider.profile?.unlockedCities.contains(liveCity.id) ?? false;
    final unlockStatus = provider.unlockStatus(liveCity);
    final canUnlock = !isCityUnlocked && unlockStatus.isUnlockable;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AvatarColors.darkBlue.withAlpha(204),
        middle:
            Text(liveCity.name, style: const TextStyle(color: Colors.white)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Consumer<AvatarProvider>(
              builder: (context, liveProvider, _) {
                final fav = liveProvider.isFavorite(liveCity.id);
                return GestureDetector(
                  onTap: () => liveProvider.toggleFavorite(liveCity),
                  child: Icon(
                      fav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                      color: fav ? Colors.redAccent : Colors.white,
                      size: 22),
                );
              },
            ),
            const SizedBox(width: 14),
            isCityUnlocked
                ? const Icon(CupertinoIcons.check_mark_circled_solid,
                    color: Colors.green)
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed:
                        canUnlock ? () => provider.unlockCity(liveCity) : null,
                    child: Text(
                      canUnlock ? 'Unlock' : unlockStatus.description,
                      style: const TextStyle(color: AvatarColors.gold),
                    ),
                  ),
          ],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AvatarColors.darkBlue,
              Color(0xFF07111F),
              Color(0xFF11182C)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Hero image with Arabic name overlay
            SliverToBoxAdapter(
              child: SizedBox(
                height: 280,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkCityImage(
                        url: liveCity.displayImageUrl,
                        fallbackAsset: liveCity.fallbackAssetPath,
                        fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.72)
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(liveCity.nameAr,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.none)),
                          const SizedBox(height: 4),
                          Text(liveCity.region,
                              style: const TextStyle(
                                  color: AvatarColors.sand,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.none)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Stat chips row
                  Row(
                    children: [
                      _StatChip(
                          icon: CupertinoIcons.bolt_fill,
                          label:
                              '${liveCity.tasks.fold<int>(0, (t, task) => t + task.reward.xp)} XP'),
                      const SizedBox(width: 10),
                      _StatChip(
                          icon: CupertinoIcons.camera_fill,
                          label:
                              '${liveCity.completedTasksCount}/${liveCity.tasks.length} shots'),
                      const SizedBox(width: 10),
                      _StatChip(
                        icon: isCityUnlocked
                            ? CupertinoIcons.lock_open_fill
                            : CupertinoIcons.lock_fill,
                        label: isCityUnlocked
                            ? 'Unlocked'
                            : unlockStatus.description,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Location specs card (population + founded)
                  if (liveCity.population.isNotEmpty ||
                      liveCity.founded.isNotEmpty) ...[
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      borderRadius: BorderRadius.circular(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: _SpecItem(
                              icon: CupertinoIcons.group_solid,
                              label: 'EST. POPULATION',
                              value: liveCity.population.isNotEmpty
                                  ? liveCity.population
                                  : 'N/A',
                            ),
                          ),
                          Container(
                              width: 1,
                              height: 36,
                              color: Colors.white.withValues(alpha: 0.12)),
                          Expanded(
                            child: _SpecItem(
                              icon: CupertinoIcons.calendar,
                              label: 'ESTABLISHED',
                              value: liveCity.founded.isNotEmpty
                                  ? liveCity.founded
                                  : 'Ancient',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Scouting brief (description / wiki)
                  const _SectionLabel(
                      title: 'Scouting Brief',
                      icon: CupertinoIcons.doc_text_fill),
                  const SizedBox(height: 10),
                  _ContentCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          liveCity.wikiSummary ?? liveCity.description,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 15, height: 1.5),
                        ),
                        if (liveCity.wikiSourceUrl != null) ...[
                          const SizedBox(height: 10),
                          SelectableText('Source: ${liveCity.wikiSourceUrl}',
                              style: const TextStyle(
                                  color: AvatarColors.sand,
                                  fontSize: 11,
                                  height: 1.4)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Historical context
                  if (liveCity.history.isNotEmpty) ...[
                    const _SectionLabel(
                        title: 'Historical Context',
                        icon: CupertinoIcons.hourglass),
                    const SizedBox(height: 10),
                    _ContentCard(
                      child: Text(liveCity.history,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              height: 1.5)),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Shot list (tasks)
                  const _SectionLabel(
                      title: 'Shot List',
                      icon: CupertinoIcons.camera_viewfinder),
                  const SizedBox(height: 10),
                  if (!isCityUnlocked && !unlockStatus.isUnlockable)
                    _LockedShotList(cityName: liveCity.name)
                  else ...[
                    // Pending tasks first
                    for (final task
                        in liveCity.tasks.where((t) => !t.isCompleted))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CityTaskCard(
                          task: task,
                          isCompleting: provider.isUploadingTask(task.id),
                          onComplete: () =>
                              _completeTask(context, provider, liveCity, task),
                        ),
                      ),
                    // Completed tasks dimmed
                    if (liveCity.tasks.any((t) => t.isCompleted)) ...[
                      const SizedBox(height: 8),
                      const Text('Captured Shots',
                          style: TextStyle(
                              color: AvatarColors.sand,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 10),
                      for (final task
                          in liveCity.tasks.where((t) => t.isCompleted))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Opacity(
                            opacity: 0.55,
                            child: CityTaskCard(task: task, onComplete: () {}),
                          ),
                        ),
                    ],
                  ],

                  // Badges
                  if (liveCity.badges.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const _SectionLabel(
                        title: 'Badges', icon: CupertinoIcons.star_fill),
                    const SizedBox(height: 10),
                    _ContentCard(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: liveCity.badges
                            .map((badge) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: badge.rarity.color
                                        .withValues(alpha: 0.16),
                                    border: Border.all(
                                        color: badge.rarity.color
                                            .withValues(alpha: 0.35)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(badge.name,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 3),
                                      Text(badge.rarity.label,
                                          style: TextStyle(
                                              color: badge.rarity.color,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeTask(
    BuildContext context,
    AvatarProvider provider,
    City city,
    CityTask task,
  ) async {
    try {
      await provider.completeTask(city, task);
    } on PhotoPickCanceledException {
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('No photo selected'),
          content: const Text(
            'Take a photo or choose one from your gallery to complete this shot.',
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Upload failed'),
          content: Text(_uploadErrorMessage(error)),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  String _uploadErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      return error.message ?? _firebaseErrorLabel(error.code);
    }
    if (error is FirebaseException) {
      return error.message ?? _firebaseErrorLabel(error.code);
    }
    if (error is PlatformException) {
      return error.message ?? _firebaseErrorLabel(error.code);
    }
    return error.toString();
  }

  String _firebaseErrorLabel(String code) {
    return switch (code) {
      'permission-denied' || 'unauthorized' => 'Permission denied.',
      'authentication-required' ||
      'unauthenticated' =>
        'Authentication required. Please sign in again.',
      'bucket-not-found' ||
      'storage/bucket-not-found' =>
        'Storage bucket missing.',
      'quota-exceeded' || 'storage/quota-exceeded' => 'Storage quota exceeded.',
      'canceled' || 'cancelled' || 'storage/canceled' => 'Upload cancelled.',
      'retry-limit-exceeded' ||
      'storage/retry-limit-exceeded' =>
        'Network unavailable. Retry limit exceeded.',
      'object-too-large' || 'storage/object-too-large' => 'File too large.',
      _ => 'Firebase error: $code',
    };
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionLabel({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AvatarColors.gold, size: 15),
        const SizedBox(width: 8),
        Text(title.toUpperCase(),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0)),
      ],
    );
  }
}

class _ContentCard extends StatelessWidget {
  final Widget child;
  const _ContentCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AvatarColors.darkCard.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: child,
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: AvatarColors.darkCard.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: AvatarColors.gold),
            const SizedBox(width: 5),
            Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SpecItem(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: AvatarColors.sand, size: 12),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  color: AvatarColors.sand,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5)),
        ]),
        const SizedBox(height: 4),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold))),
      ],
    );
  }
}

class _LockedShotList extends StatelessWidget {
  final String cityName;
  const _LockedShotList({required this.cityName});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      backgroundColor: AvatarColors.royalBlue.withValues(alpha: 0.2),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle),
            child: const Icon(CupertinoIcons.lock_fill,
                color: AvatarColors.sand, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Shot List Locked',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const SizedBox(height: 3),
                Text('Unlock $cityName to view locations and photo challenges.',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
