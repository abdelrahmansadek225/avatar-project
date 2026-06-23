import 'dart:convert';

import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';
import 'package:culture_egypt/features/activity/domain/repositories/activity_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  const ActivityRepositoryImpl(this._preferences);

  final SharedPreferences _preferences;

  static const _favoritesKey = 'favorite_landmark_ids_v1';
  static const _recentKey = 'recently_viewed_places_v1';

  @override
  Future<Set<String>> getFavoriteIds() async =>
      (_preferences.getStringList(_favoritesKey) ?? const []).toSet();

  @override
  Future<void> setFavorite(
    String landmarkId, {
    required bool isFavorite,
  }) async {
    final ids = await getFavoriteIds();
    isFavorite ? ids.add(landmarkId) : ids.remove(landmarkId);
    await _preferences.setStringList(_favoritesKey, ids.toList()..sort());
  }

  @override
  Future<List<RecentPlace>> getRecentlyViewed() async {
    final encoded = _preferences.getStringList(_recentKey) ?? const [];
    return encoded.map((item) {
      final json = jsonDecode(item) as Map<String, Object?>;
      return RecentPlace.fromJson(json);
    }).toList();
  }

  @override
  Future<void> addRecentlyViewed(RecentPlace place) async {
    final items = await getRecentlyViewed();
    items.removeWhere((item) => item.id == place.id && item.type == place.type);
    items.insert(0, place);
    final limited = items.take(12).map((item) => jsonEncode(item.toJson()));
    await _preferences.setStringList(_recentKey, limited.toList());
  }
}
