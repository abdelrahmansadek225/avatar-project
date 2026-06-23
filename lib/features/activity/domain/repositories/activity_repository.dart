import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';

abstract interface class ActivityRepository {
  Future<Set<String>> getFavoriteIds();
  Future<void> setFavorite(String landmarkId, {required bool isFavorite});
  Future<List<RecentPlace>> getRecentlyViewed();
  Future<void> addRecentlyViewed(RecentPlace place);
}
