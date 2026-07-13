import 'package:flutter/material.dart';

import '../../core/theme/avatar_colors.dart';
import 'geojson_polygon.dart'; // Import the new GeoJsonPolygon entity

class City {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String region;
  final String imageUrl;
  final String? wikiSummary;
  final String? wikiSourceUrl;
  final String? wikiImageUrl;
  final double? latitude;
  final double? longitude;
  final GeoJsonPolygon polygon;
  final List<CityTask> tasks;
  final List<Badge> badges;
  final String history;
  final String population;
  final String founded;

  City({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.region,
    required this.imageUrl,
    this.wikiSummary,
    this.wikiSourceUrl,
    this.wikiImageUrl,
    this.latitude,
    this.longitude,
    required this.polygon,
    required this.tasks,
    required this.badges,
    required this.history,
    required this.population,
    required this.founded,
  });

  int get completedTasksCount => tasks.where((task) => task.isCompleted).length;

  String get displayImageUrl => imageUrl.startsWith('assets/')
      ? imageUrl
      : wikiImageUrl?.isNotEmpty == true
          ? wikiImageUrl!
          : imageUrl;

  String get searchBlob {
    final buffer = StringBuffer()
      ..write(name)
      ..write(' ')
      ..write(nameAr)
      ..write(' ')
      ..write(region)
      ..write(' ')
      ..write(description)
      ..write(' ')
      ..write(history)
      ..write(' ')
      ..write(population)
      ..write(' ')
      ..write(founded)
      ..write(' ')
      ..write(wikiSummary ?? '');

    for (final task in tasks) {
      buffer
        ..write(' ')
        ..write(task.title)
        ..write(' ')
        ..write(task.description)
        ..write(' ')
        ..write(task.locationHint)
        ..write(' ')
        ..write(task.reward.title ?? '')
        ..write(' ')
        ..write(task.reward.badgeId ?? '');
    }

    for (final badge in badges) {
      buffer
        ..write(' ')
        ..write(badge.name)
        ..write(' ')
        ..write(badge.description);
    }

    return buffer.toString().toLowerCase();
  }

  City copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? description,
    String? region,
    String? imageUrl,
    String? wikiSummary,
    String? wikiSourceUrl,
    String? wikiImageUrl,
    double? latitude,
    double? longitude,
    GeoJsonPolygon? polygon,
    List<CityTask>? tasks,
    List<Badge>? badges,
    String? history,
    String? population,
    String? founded,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      region: region ?? this.region,
      imageUrl: imageUrl ?? this.imageUrl,
      wikiSummary: wikiSummary ?? this.wikiSummary,
      wikiSourceUrl: wikiSourceUrl ?? this.wikiSourceUrl,
      wikiImageUrl: wikiImageUrl ?? this.wikiImageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      polygon: polygon ?? this.polygon,
      tasks: tasks ?? this.tasks,
      badges: badges ?? this.badges,
      history: history ?? this.history,
      population: population ?? this.population,
      founded: founded ?? this.founded,
    );
  }

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'],
      name: json['name'],
      nameAr: json['nameAr'],
      description: json['description'],
      region: json['region'],
      imageUrl: json['imageUrl'],
      wikiSummary: json['wikiSummary'],
      wikiSourceUrl: json['wikiSourceUrl'],
      wikiImageUrl: json['wikiImageUrl'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      polygon: GeoJsonPolygon.fromJson(
          json['polygon']), // Assuming GeoJSON will be nested under 'polygon'
      tasks: (json['tasks'] as List).map((t) => CityTask.fromJson(t)).toList(),
      badges: (json['badges'] as List? ?? [])
          .map((b) => Badge.fromJson(b))
          .toList(),
      history: json['history'] ?? '',
      population: json['population'] ?? '',
      founded: json['founded'] ?? '',
    );
  }
}

class CityTask {
  final String id;
  final String title;
  final String description;
  final TaskType type;
  final int requiredPhotos;
  final String locationHint;
  final TaskReward reward;
  bool isCompleted;

  CityTask({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.requiredPhotos,
    required this.locationHint,
    required this.reward,
    this.isCompleted = false,
  });

  IconData get icon {
    return switch (type) {
      TaskType.photo => Icons.camera_alt,
      TaskType.checkIn => Icons.place,
      TaskType.explore => Icons.travel_explore,
      TaskType.challenge => Icons.star,
    };
  }

  factory CityTask.fromJson(Map<String, dynamic> json) {
    return CityTask(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: TaskType.values
          .firstWhere((e) => e.toString() == 'TaskType.${json['type']}'),
      requiredPhotos: json['requiredPhotos'] ?? 1,
      locationHint: json['locationHint'] ?? '',
      reward: TaskReward.fromJson(json['reward']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}

enum TaskType { photo, checkIn, explore, challenge }

class TaskReward {
  final int xp;
  final String? badgeId;
  final String? frameId;
  final String? title;

  const TaskReward({required this.xp, this.badgeId, this.frameId, this.title});

  factory TaskReward.fromJson(Map<String, dynamic> json) {
    return TaskReward(
      xp: json['xp'],
      badgeId: json['badgeId'],
      frameId: json['frameId'],
      title: json['title'],
    );
  }
}

class Badge {
  final String id;
  final String name;
  final String description;
  final Rarity rarity;
  final String cityId;
  final bool isEarned;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.cityId,
    this.isEarned = false,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      rarity: Rarity.values
          .firstWhere((e) => e.toString() == 'Rarity.${json['rarity']}'),
      cityId: json['cityId'],
      isEarned: json['isEarned'] ?? false,
    );
  }
}

enum Rarity {
  common,
  rare,
  epic,
  legendary;

  String get label => name[0].toUpperCase() + name.substring(1);

  Color get color {
    return switch (this) {
      Rarity.common => AvatarColors.sand,
      Rarity.rare => AvatarColors.skyBlue,
      Rarity.epic => AvatarColors.gold,
      Rarity.legendary => AvatarColors.deepGold,
    };
  }
}

class UserProfile {
  final String id;
  final String displayName;
  final String avatarUrl;
  final String selectedFrameId;
  final String selectedTitleId;
  final List<String> featuredBadgeIds;
  final List<String> earnedBadges;
  final List<String> unlockedFrames;
  final List<String> unlockedCities;
  final List<String> completedTasks;
  final List<String> favoriteCities;
  int totalXP;
  int level;

  UserProfile({
    required this.id,
    required this.displayName,
    required this.avatarUrl,
    required this.selectedFrameId,
    required this.selectedTitleId,
    required this.featuredBadgeIds,
    required this.earnedBadges,
    required this.unlockedFrames,
    required this.unlockedCities,
    required this.completedTasks,
    required this.totalXP,
    required this.level,
    this.favoriteCities = const [],
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      displayName: json['displayName'],
      avatarUrl: json['avatarUrl'] ?? '',
      selectedFrameId: json['selectedFrameId'] ?? 'gold-1',
      selectedTitleId: json['selectedTitleId'] ?? 'novice-explorer',
      featuredBadgeIds: List<String>.from(json['featuredBadgeIds'] ?? const []),
      earnedBadges: List<String>.from(json['earnedBadges'] ?? const []),
      unlockedFrames:
          List<String>.from(json['unlockedFrames'] ?? const ['gold-1']),
      unlockedCities: List<String>.from(json['unlockedCities'] ?? const []),
      completedTasks: List<String>.from(json['completedTasks'] ?? const []),
      favoriteCities: List<String>.from(json['favoriteCities'] ?? const []),
      totalXP: (json['totalXP'] ?? 0) as int,
      level: (json['level'] ?? 1) as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'avatarUrl': avatarUrl,
        'selectedFrameId': selectedFrameId,
        'selectedTitleId': selectedTitleId,
        'featuredBadgeIds': featuredBadgeIds,
        'earnedBadges': earnedBadges,
        'unlockedFrames': unlockedFrames,
        'unlockedCities': unlockedCities,
        'completedTasks': completedTasks,
        'favoriteCities': favoriteCities,
        'totalXP': totalXP,
        'level': level,
      };

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? avatarUrl,
    String? selectedFrameId,
    String? selectedTitleId,
    List<String>? featuredBadgeIds,
    List<String>? earnedBadges,
    List<String>? unlockedFrames,
    List<String>? unlockedCities,
    List<String>? completedTasks,
    List<String>? favoriteCities,
    int? totalXP,
    int? level,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      selectedFrameId: selectedFrameId ?? this.selectedFrameId,
      selectedTitleId: selectedTitleId ?? this.selectedTitleId,
      featuredBadgeIds:
          featuredBadgeIds ?? List<String>.from(this.featuredBadgeIds),
      earnedBadges: earnedBadges ?? List<String>.from(this.earnedBadges),
      unlockedFrames: unlockedFrames ?? List<String>.from(this.unlockedFrames),
      unlockedCities: unlockedCities ?? List<String>.from(this.unlockedCities),
      completedTasks: completedTasks ?? List<String>.from(this.completedTasks),
      favoriteCities: favoriteCities ?? List<String>.from(this.favoriteCities),
      totalXP: totalXP ?? this.totalXP,
      level: level ?? this.level,
    );
  }
}

enum UnlockStatusType { locked, unlockable, unlocked }

class UnlockStatus {
  const UnlockStatus._(this.type, this.distance);
  const UnlockStatus.unlocked() : this._(UnlockStatusType.unlocked, 0);
  const UnlockStatus.unlockable() : this._(UnlockStatusType.unlockable, 0);
  const UnlockStatus.locked(double distance)
      : this._(UnlockStatusType.locked, distance);

  final UnlockStatusType type;
  final double distance;

  bool get isUnlocked => type == UnlockStatusType.unlocked;
  bool get isUnlockable => type == UnlockStatusType.unlockable;

  String get description {
    if (type == UnlockStatusType.unlocked) return 'Unlocked';
    if (type == UnlockStatusType.unlockable) return 'Tap to Unlock';
    if (distance.isInfinite) return 'Location needed';
    if (distance < 1000) return '${distance.round()} m away';
    return '${(distance / 1000).toStringAsFixed(1)} km away';
  }

  Color get color {
    return switch (type) {
      UnlockStatusType.locked => Colors.grey,
      UnlockStatusType.unlockable => AvatarColors.gold,
      UnlockStatusType.unlocked => Colors.green,
    };
  }
}
