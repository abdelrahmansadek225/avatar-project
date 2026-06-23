import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/features/cities/domain/entities/city.dart';
import 'package:culture_egypt/features/cities/presentation/providers/cities_providers.dart';
import 'package:culture_egypt/features/cities/presentation/screens/city_details_screen.dart';
import 'package:culture_egypt/features/cities/presentation/viewmodels/cities_view_model.dart';
import 'package:culture_egypt/features/cities/presentation/widgets/city_card.dart';
import 'package:culture_egypt/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:culture_egypt/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:culture_egypt/features/profile/presentation/screens/profile_screen.dart';
import 'package:culture_egypt/features/search/presentation/screens/global_search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CitiesScreen extends ConsumerStatefulWidget {
  const CitiesScreen({super.key});

  @override
  ConsumerState<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends ConsumerState<CitiesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(citiesViewModelProvider);
    final viewModel = ref.read(citiesViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Culture Egypt'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Explore menu',
            icon: const Icon(Icons.explore_outlined),
            onSelected: (value) {
              final page = switch (value) {
                'dashboard' => const DashboardScreen(),
                'search' => const GlobalSearchScreen(),
                'favorites' => const FavoritesScreen(),
                _ => const ProfileScreen(),
              };
              _openPage(page);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'dashboard',
                child: ListTile(
                  leading: Icon(Icons.dashboard_outlined),
                  title: Text('Dashboard'),
                ),
              ),
              PopupMenuItem(
                value: 'search',
                child: ListTile(
                  leading: Icon(Icons.search_rounded),
                  title: Text('Global search'),
                ),
              ),
              PopupMenuItem(
                value: 'favorites',
                child: ListTile(
                  leading: Icon(Icons.favorite_border_rounded),
                  title: Text('Favorites'),
                ),
              ),
              PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text('Profile'),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: SegmentedButton<CitiesViewMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: CitiesViewMode.grid,
                  icon: Icon(Icons.grid_view_rounded),
                  tooltip: 'Grid view',
                ),
                ButtonSegment(
                  value: CitiesViewMode.list,
                  icon: Icon(Icons.view_agenda_outlined),
                  tooltip: 'List view',
                ),
              ],
              selected: {state.viewMode},
              onSelectionChanged: (selection) {
                viewModel.setViewMode(selection.first);
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadCities,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkBlue, AppColors.royalBlue],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover Egypt, city by city',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Explore living history, landscapes, and essential places.',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 22),
                            SearchBar(
                              controller: _searchController,
                              hintText: 'Search cities or famous places',
                              leading: const Icon(Icons.search_rounded),
                              trailing: [
                                if (state.query.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      _searchController.clear();
                                      viewModel.clearSearch();
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                              ],
                              onChanged: viewModel.search,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (state.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _LoadingState(),
              )
            else if (state.errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorState(
                  message: state.errorMessage!,
                  onRetry: viewModel.loadCities,
                ),
              )
            else if (state.visibleCities.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  query: state.query,
                  onClear: () {
                    _searchController.clear();
                    viewModel.clearSearch();
                  },
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 26, 24, 16),
                      child: Row(
                        children: [
                          Text(
                            state.query.isEmpty ? 'Egyptian cities' : 'Results',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${state.visibleCities.length} ${state.visibleCities.length == 1 ? 'city' : 'cities'}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _CitiesSliver(
                cities: state.visibleCities,
                viewMode: state.viewMode,
                onOpen: _openCity,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openCity(City city) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CityDetailsScreen(city: city),
      ),
    );
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _CitiesSliver extends StatelessWidget {
  const _CitiesSliver({
    required this.cities,
    required this.viewMode,
    required this.onOpen,
  });

  final List<City> cities;
  final CitiesViewMode viewMode;
  final ValueChanged<City> onOpen;

  @override
  Widget build(BuildContext context) {
    if (viewMode == CitiesViewMode.list) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        sliver: SliverList.separated(
          itemCount: cities.length,
          itemBuilder: (context, index) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: SizedBox(
                height: 168,
                child: CityCard(
                  city: cities[index],
                  isList: true,
                  onTap: () => onOpen(cities[index]),
                ),
              ),
            ),
          ),
          separatorBuilder: (context, index) => const SizedBox(height: 14),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final columns = width >= 1080
              ? 3
              : width >= 650
              ? 2
              : 1;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              mainAxisExtent: 390,
            ),
            delegate: SliverChildBuilderDelegate(
              childCount: cities.length,
              (context, index) => CityCard(
                city: cities[index],
                onTap: () => onOpen(cities[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 18),
          Text('Unfolding the map…'),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No cities found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'We could not find a match for “$query”.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.tonal(
              onPressed: onClear,
              child: const Text('Clear search'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
