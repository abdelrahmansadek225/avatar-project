import 'package:culture_egypt/features/activity/data/repositories/activity_repository_impl.dart';
import 'package:culture_egypt/features/activity/domain/entities/recent_place.dart';
import 'package:culture_egypt/features/activity/domain/repositories/activity_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

final activityRepositoryProvider = FutureProvider<ActivityRepository>((
  ref,
) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  return ActivityRepositoryImpl(preferences);
});

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, Set<String>>(
      FavoritesController.new,
    );

class FavoritesController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final repository = await ref.watch(activityRepositoryProvider.future);
    return repository.getFavoriteIds();
  }

  Future<void> toggle(String landmarkId) async {
    final current = state.valueOrNull ?? await future;
    final next = {...current};
    final shouldAdd = !next.remove(landmarkId);
    if (shouldAdd) next.add(landmarkId);
    state = AsyncData(next);
    final repository = await ref.read(activityRepositoryProvider.future);
    await repository.setFavorite(landmarkId, isFavorite: shouldAdd);
  }
}

final recentlyViewedProvider =
    AsyncNotifierProvider<RecentlyViewedController, List<RecentPlace>>(
      RecentlyViewedController.new,
    );

class RecentlyViewedController extends AsyncNotifier<List<RecentPlace>> {
  @override
  Future<List<RecentPlace>> build() async {
    final repository = await ref.watch(activityRepositoryProvider.future);
    return repository.getRecentlyViewed();
  }

  Future<void> record(RecentPlace place) async {
    final current = state.valueOrNull ?? await future;
    final next = [
      place,
      ...current.where(
        (item) => item.id != place.id || item.type != place.type,
      ),
    ].take(12).toList();
    state = AsyncData(next);
    final repository = await ref.read(activityRepositoryProvider.future);
    await repository.addRecentlyViewed(place);
  }
}
