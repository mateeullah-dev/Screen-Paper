import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_loading.dart';
import '../../../../router/app_router.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/domain/entities/auth_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subscription/presentation/providers/subscription_provider.dart';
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

    final authState = ref.watch(authNotifierProvider).valueOrNull;
    final isAuthenticated = authState is AuthAuthenticated;
    final user = isAuthenticated ? (authState).user : null;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      bottomNavigationBar: const BannerAdWidget(),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: colorScheme.primaryContainer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isAuthenticated) ...[
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: colorScheme.primary,
                      backgroundImage: user?.avatarUrl != null
                          ? NetworkImage(user!.avatarUrl!)
                          : null,
                      child: user?.avatarUrl == null
                          ? Text(
                              (user?.name.isNotEmpty == true)
                                  ? user!.name[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.name ?? '',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else ...[
                    Icon(
                      Icons.wallpaper_rounded,
                      color: colorScheme.primary,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Wallpapers',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home_rounded, color: colorScheme.primary),
              title: const Text('Home'),
              selected: true,
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: Icon(Icons.bookmark_rounded, color: colorScheme.primary),
              title: const Text('Saved Wallpapers'),
              onTap: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.savedWallpapers);
              },
            ),
            ListTile(
              leading: Icon(Icons.subscriptions_rounded, color: colorScheme.primary),
              title: const Text('Subscription'),
              onTap: () {
                Navigator.of(context).pop();
                final subState = ref.read(subscriptionNotifierProvider).valueOrNull;
                final isSubscribed = subState?.isEntitled ?? false;
                context.push(isSubscribed ? AppRoutes.subscriptionManage : AppRoutes.paywall);
              },
            ),
            if (isAuthenticated)
              ListTile(
                leading: Icon(Icons.logout_rounded, color: colorScheme.error),
                title: Text('Logout', style: TextStyle(color: colorScheme.error)),
                onTap: () {
                  Navigator.of(context).pop();
                  ref.read(authNotifierProvider.notifier).logout();
                },
              )
            else
              ListTile(
                leading: Icon(Icons.login_rounded, color: colorScheme.primary),
                title: const Text('Login'),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.login);
                },
              ),
          ],
        ),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: colorScheme.surfaceContainerLowest,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 64,
            leading: Builder(
              builder: (ctx) => Padding(
                padding: const EdgeInsets.all(10),
                child: InkWell(
                  onTap: () => Scaffold.of(ctx).openDrawer(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.menu_rounded,
                      // color: colorScheme.primary,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search...',
                  onChanged: _onSearchChanged,
                  constraints: const BoxConstraints.tightFor(height: 40),    
                  leading: const Icon(Icons.search, size: 28),
                  
                  trailing: [
                    if (_isSearching)
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: _clearSearch,
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
            ],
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
