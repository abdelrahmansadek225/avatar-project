import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/avatar_colors.dart';
import '../../domain/entities/city.dart';
import '../providers/avatar_provider.dart';
import '../widgets/badge_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/network_city_image.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _nameController = TextEditingController();
  String? _syncedProfileId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final profile = provider.profile;
    final user = FirebaseAuth.instance.currentUser;

    if (profile == null) {
      return const CupertinoPageScaffold(
          child: Center(child: CupertinoActivityIndicator()));
    }

    if (_syncedProfileId != profile.id) {
      _syncedProfileId = profile.id;
      _nameController.text = profile.displayName;
    }

    final avatarUrl =
        profile.avatarUrl.isNotEmpty ? profile.avatarUrl : user?.photoURL ?? '';
    final selectedFrame = provider.selectedFrame;
    final selectedTitle = provider.selectedTitle;
    final earnedBadges = provider.earnedBadges;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AvatarColors.darkBlue.withValues(alpha: 0.72),
        border: null,
        middle: const Text('Profile', style: TextStyle(color: Colors.white)),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () async => FirebaseAuth.instance.signOut(),
          child: const Icon(CupertinoIcons.square_arrow_right,
              color: AvatarColors.gold),
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AvatarColors.darkBlue,
              Color(0xFF08111F),
              Color(0xFF1A2741)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            children: [
              // Hero Card with GlassCard
              GlassCard(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: provider.isUploadingAvatar
                              ? null
                              : () => _changeAvatar(context, provider),
                          child: Container(
                            width: 124,
                            height: 124,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: selectedFrame.color, width: 4),
                              boxShadow: [
                                BoxShadow(
                                    color: selectedFrame.color
                                        .withValues(alpha: 0.3),
                                    blurRadius: 24)
                              ],
                            ),
                            child: ClipOval(
                              child: provider.isUploadingAvatar
                                  ? const ColoredBox(
                                      color: AvatarColors.darkSurface,
                                      child: Center(
                                        child: CupertinoActivityIndicator(),
                                      ),
                                    )
                                  : _buildAvatarImage(
                                      avatarUrl, provider.localAvatarBytes),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(36, 36),
                            onPressed: provider.isUploadingAvatar
                                ? null
                                : () => _changeAvatar(context, provider),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AvatarColors.gold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AvatarColors.darkBlue, width: 2),
                              ),
                              child: const Icon(
                                CupertinoIcons.camera_fill,
                                size: 16,
                                color: AvatarColors.darkBlue,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: ShapeDecoration(
                                color: selectedFrame.color,
                                shape: const StadiumBorder()),
                            child: Text('Lv.${profile.level}',
                                style: const TextStyle(
                                    color: AvatarColors.darkBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(profile.displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(selectedTitle.label,
                        style: const TextStyle(
                            color: AvatarColors.gold, fontSize: 13)),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: provider.levelProgress,
                        color: selectedFrame.color,
                        backgroundColor: AvatarColors.darkSurface,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${profile.totalXP} XP',
                            style: const TextStyle(
                                color: AvatarColors.sand, fontSize: 12)),
                        Text('${provider.nextLevelXP} XP to next level',
                            style: const TextStyle(
                                color: AvatarColors.sand, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Stats grid using StatTile
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 360;
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isNarrow ? 1.25 : 1.45,
                    children: [
                      StatTile(
                          icon: CupertinoIcons.location_solid,
                          value: '${profile.unlockedCities.length}',
                          label: 'Cities Unlocked'),
                      StatTile(
                          icon: CupertinoIcons.check_mark_circled_solid,
                          value: '${profile.completedTasks.length}',
                          label: 'Tasks Done'),
                      StatTile(
                          icon: CupertinoIcons.star_fill,
                          value: '${profile.earnedBadges.length}',
                          label: 'Badges'),
                      StatTile(
                          icon: CupertinoIcons.photo_fill,
                          value: '${profile.unlockedFrames.length}',
                          label: 'Frames'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              const SectionHeader(title: 'Favorite City'),
              _FavoriteCityPanel(city: provider.favoriteCity),
              const SizedBox(height: 16),

              // Edit section
              GlassCard(
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Edit Profile',
                        style: TextStyle(
                            color: AvatarColors.gold,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _TextField(
                        controller: _nameController,
                        placeholder: 'Display name'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        color: AvatarColors.darkSurface,
                        borderRadius: BorderRadius.circular(14),
                        onPressed: provider.isUploadingAvatar
                            ? null
                            : () => _changeAvatar(context, provider),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (provider.isUploadingAvatar)
                              const CupertinoActivityIndicator()
                            else
                              const Icon(CupertinoIcons.camera_fill,
                                  color: AvatarColors.gold, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              provider.isUploadingAvatar
                                  ? 'Uploading photo…'
                                  : 'Upload photo from phone',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        onPressed: () => provider.updateProfile(
                          displayName: _nameController.text,
                        ),
                        child: const Text('Save name'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Badges
              SectionHeader(
                  title: 'My Badges',
                  trailing: '${profile.earnedBadges.length} earned'),
              earnedBadges.isEmpty
                  ? const EmptyState(
                      icon: CupertinoIcons.star_slash_fill,
                      title: 'No Badges Yet',
                      message: 'Complete tasks to earn exclusive badges!',
                    )
                  : SizedBox(
                      height: 146,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: earnedBadges.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) =>
                            BadgeCard(badge: earnedBadges[i]),
                      ),
                    ),
              const SizedBox(height: 16),

              // Title picker
              const SectionHeader(title: 'Titles'),
              _buildTitles(context, provider),
              const SizedBox(height: 16),

              // Frame picker
              const SectionHeader(title: 'Frames'),
              _buildFrames(context, provider),
              const SizedBox(height: 16),

              // Badge showcase
              SectionHeader(
                  title: 'Showcase',
                  trailing: '${provider.featuredBadges.length}/3'),
              _buildBadgeShowcase(context, provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarImage(String avatarUrl, Uint8List? localBytes) {
    if (avatarUrl.startsWith('localavatar://') && localBytes != null) {
      return Image.memory(localBytes, fit: BoxFit.cover);
    }
    if (avatarUrl.isNotEmpty && !avatarUrl.startsWith('localavatar://')) {
      return CachedNetworkImage(
        imageUrl: avatarUrl,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => _AvatarFallback(),
      );
    }
    return _AvatarFallback();
  }

  Future<void> _changeAvatar(
      BuildContext context, AvatarProvider provider) async {
    final source = await showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Profile photo'),
        message: const Text('Take a new photo or choose one from your gallery'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text('Take photo'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text('Choose from gallery'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (source == null || !context.mounted) return;

    try {
      await provider.updateAvatarPhoto(source: source);
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Photo updated'),
          content: const Text('Your profile picture was saved.'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on PhotoPickCanceledException {
      return;
    } catch (error) {
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Could not update photo'),
          content: Text('$error'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTitles(BuildContext context, AvatarProvider provider) {
    final titles = provider.unlockedTitles;
    if (titles.isEmpty) {
      return const EmptyState(
        icon: CupertinoIcons.flag,
        title: 'No Titles Yet',
        message: 'Complete tasks to unlock titles.',
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: titles.map((title) {
        final selected = title.id == provider.profile?.selectedTitleId;
        return GestureDetector(
          onTap: () => provider.updateProfile(selectedTitleId: title.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? AvatarColors.gold.withValues(alpha: 0.22)
                  : AvatarColors.darkSurface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color: selected ? AvatarColors.gold : Colors.white12),
            ),
            child: Text(title.label,
                style: TextStyle(
                    color: selected ? AvatarColors.gold : Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFrames(BuildContext context, AvatarProvider provider) {
    final frames = provider.unlockedFrames;
    if (frames.isEmpty) {
      return const EmptyState(
        icon: CupertinoIcons.photo_on_rectangle,
        title: 'No Frames Yet',
        message: 'Earn XP to unlock unique profile frames!',
      );
    }
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: frames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final frame = frames[i];
          final selected = frame.id == provider.profile?.selectedFrameId;
          return GestureDetector(
            onTap: () => provider.updateProfile(selectedFrameId: frame.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected
                    ? frame.color.withValues(alpha: 0.26)
                    : AvatarColors.darkSurface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: selected ? frame.color : Colors.white12,
                    width: selected ? 2 : 1),
              ),
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: frame.color, width: 4)),
                  ),
                  const SizedBox(height: 6),
                  Text(frame.label.split(' ').take(2).join(' '),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBadgeShowcase(BuildContext context, AvatarProvider provider) {
    final earned = provider.earnedBadges;
    final featuredIds = provider.profile?.featuredBadgeIds ?? const <String>[];
    if (earned.isEmpty) {
      return const EmptyState(
        icon: CupertinoIcons.star,
        title: 'No Badges Yet',
        message: 'Complete city tasks to earn badges.',
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: earned.map((badge) {
        final selected = featuredIds.contains(badge.id);
        return GestureDetector(
          onTap: () {
            final next = List<String>.from(featuredIds);
            if (selected) {
              next.remove(badge.id);
            } else {
              if (next.length == 3) next.removeAt(0);
              next.add(badge.id);
            }
            provider.updateProfile(featuredBadgeIds: next);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? badge.rarity.color.withValues(alpha: 0.24)
                  : AvatarColors.darkSurface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected ? badge.rarity.color : Colors.white12,
                  width: selected ? 2 : 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(CupertinoIcons.star_fill,
                  color: badge.rarity.color, size: 16),
              const SizedBox(width: 6),
              Text(badge.name,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

class _FavoriteCityPanel extends StatelessWidget {
  const _FavoriteCityPanel({required this.city});

  final City? city;

  @override
  Widget build(BuildContext context) {
    if (city == null) {
      return const EmptyState(
        icon: CupertinoIcons.heart,
        title: 'No favorite city yet',
        message: 'Tap a city heart to choose your favorite.',
      );
    }

    return GlassCard(
      borderRadius: BorderRadius.circular(18),
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 116,
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkCityImage(
                url: city!.displayImageUrl,
                fallbackAsset: city!.fallbackAssetPath,
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.04),
                      Colors.black.withValues(alpha: 0.78),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.heart_fill,
                        color: Colors.redAccent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        city!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AvatarColors.darkSurface,
      child: const Icon(CupertinoIcons.person_fill,
          size: 54, color: AvatarColors.gold),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  const _TextField({required this.controller, required this.placeholder});

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      clearButtonMode: OverlayVisibilityMode.editing,
      style: const TextStyle(color: Colors.white),
      placeholderStyle: const TextStyle(color: Colors.white54),
      decoration: BoxDecoration(
        color: AvatarColors.darkSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
    );
  }
}
