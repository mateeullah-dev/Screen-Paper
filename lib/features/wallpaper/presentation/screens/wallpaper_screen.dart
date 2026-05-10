import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/wallpaper_entity.dart';
import '../providers/wallpaper_provider.dart';
import '../widgets/wallpaper_card.dart';

class WallpaperScreen extends ConsumerStatefulWidget {
  const WallpaperScreen({super.key});

  @override
  ConsumerState<WallpaperScreen> createState() => _WallpaperScreenState();
}

class _WallpaperScreenState extends ConsumerState<WallpaperScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isSearching) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      ref.read(wallpaperNotifierProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String query) {
    setState(() => _isSearching = query.isNotEmpty);
    _debounce?.cancel();
    if (query.isEmpty) {
      ref.read(wallpaperSearchNotifierProvider.notifier).clear();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(wallpaperSearchNotifierProvider.notifier).search(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _debounce?.cancel();
    setState(() => _isSearching = false);
    ref.read(wallpaperSearchNotifierProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final wallpapersAsync = ref.watch(wallpaperNotifierProvider);
    final searchAsync = ref.watch(wallpaperSearchNotifierProvider);

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      bottomNavigationBar: const BannerAdWidget(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                MediaQuery.of(context).padding.top + 12,
                12,
                4,
              ),
              child: SearchBar(
                controller: _searchController,
                hintText: 'Search wallpapers...',
                onChanged: _onSearchChanged,
                leading: const Icon(Icons.search),
                trailing: [
                  if (_isSearching)
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _clearSearch,
                    ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () =>
                        ref.read(wallpaperNotifierProvider.notifier).refresh(),
                  ),
                ],
              ),
            ),
          ),
          if (_isSearching)
            searchAsync.when(
              loading: () =>
                  const SliverFillRemaining(child: AppLoading()),
              error: (e, _) => SliverFillRemaining(
                child: ErrorView(
                  message: e.toString(),
                  onRetry: () => ref
                      .read(wallpaperSearchNotifierProvider.notifier)
                      .search(_searchController.text),
                ),
              ),
              data: (results) => results.isEmpty && !searchAsync.isLoading
                  ? SliverFillRemaining(
                      child: _EmptySearch(
                        colorScheme: colorScheme,
                      ),
                    )
                  : _WallpaperGrid(wallpapers: results),
            )
          else
            wallpapersAsync.when(
              loading: () =>
                  const SliverFillRemaining(child: AppLoading()),
              error: (e, _) => SliverFillRemaining(
                child: ErrorView(
                  message: e.toString(),
                  onRetry: () =>
                      ref.read(wallpaperNotifierProvider.notifier).refresh(),
                ),
              ),
              data: (wallpapers) => _WallpaperGrid(wallpapers: wallpapers),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.of(context).padding.bottom + 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperGrid extends StatelessWidget {
  const _WallpaperGrid({required this.wallpapers});
  final List<WallpaperEntity> wallpapers;

  int _crossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 5;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) =>
              WallpaperCard(wallpapers: wallpapers, index: index),
          childCount: wallpapers.length,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _crossAxisCount(context),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.62,
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_search, size: 64, color: colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }
}
