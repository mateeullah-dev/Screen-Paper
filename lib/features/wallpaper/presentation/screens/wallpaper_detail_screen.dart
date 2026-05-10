import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ads/interstitial_ad_helper.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../data/repositories/wallpaper_repository_impl.dart';
import '../../domain/entities/wallpaper_entity.dart';
import '../../domain/entities/wallpaper_target.dart';
import '../../domain/usecases/set_wallpaper_usecase.dart';
import '../providers/wallpaper_provider.dart';

class WallpaperDetailArgs {
  const WallpaperDetailArgs({
    required this.wallpapers,
    required this.initialIndex,
  });
  final List<WallpaperEntity> wallpapers;
  final int initialIndex;
}

class WallpaperDetailScreen extends StatefulWidget {
  const WallpaperDetailScreen({super.key, required this.args});
  final WallpaperDetailArgs args;

  @override
  State<WallpaperDetailScreen> createState() => _WallpaperDetailScreenState();
}

class _WallpaperDetailScreenState extends State<WallpaperDetailScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.args.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallpapers = widget.args.wallpapers;
    final isDesktop = MediaQuery.of(context).size.width >= 600;
    final canGoPrev = _currentIndex > 0;
    final canGoNext = _currentIndex < wallpapers.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ),
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: wallpapers.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, index) => _WallpaperPage(
                wallpaper: wallpapers[index],
                isInitial: index == widget.args.initialIndex,
              ),
            ),
            if (isDesktop) ...[
              Positioned(
                left: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: canGoPrev ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: _NavArrow(
                      icon: Icons.arrow_back_ios_rounded,
                      onTap: canGoPrev ? () => _goTo(_currentIndex - 1) : null,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: canGoNext ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: _NavArrow(
                      icon: Icons.arrow_forward_ios_rounded,
                      onTap: canGoNext ? () => _goTo(_currentIndex + 1) : null,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WallpaperPage extends StatelessWidget {
  const _WallpaperPage({required this.wallpaper, required this.isInitial});
  final WallpaperEntity wallpaper;
  final bool isInitial;

  Color get _dominantColor {
    try {
      return Color(int.parse(wallpaper.color.replaceFirst('#', '0xff')));
    } catch (_) {
      return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: wallpaper.regularUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => CachedNetworkImage(
        imageUrl: wallpaper.thumbUrl,
        fit: BoxFit.contain,
      ),
      errorWidget: (context, url, error) => const Icon(
        Icons.broken_image_outlined,
        color: Colors.white54,
        size: 64,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: _dominantColor.withValues(alpha: 0.3)),
        Center(
          child: isInitial
              ? Hero(tag: 'wallpaper_${wallpaper.id}', child: image)
              : image,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _InfoOverlay(wallpaper: wallpaper),
        ),
      ],
    );
  }
}

class _InfoOverlay extends ConsumerWidget {
  const _InfoOverlay({required this.wallpaper});
  final WallpaperEntity wallpaper;

  void _showSetWallpaperSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SetWallpaperSheet(wallpaper: wallpaper),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(
      savedWallpapersNotifierProvider.select(
        (list) => list.any((e) => e.id == wallpaper.id),
      ),
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.85),
            Colors.transparent,
          ],
          stops: const [0.0, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (wallpaper.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                wallpaper.description,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallpaper.photographerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '@${wallpaper.photographerUsername}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.favorite, color: Colors.redAccent, size: 16),
              const SizedBox(width: 4),
              Text(
                '${wallpaper.likes}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => ref
                    .read(savedWallpapersNotifierProvider.notifier)
                    .toggle(wallpaper),
                child: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? Colors.amber : Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _showSetWallpaperSheet(context),
            icon: const Icon(Icons.wallpaper_rounded),
            label: const Text('Set as Wallpaper'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetWallpaperSheet extends ConsumerStatefulWidget {
  const _SetWallpaperSheet({required this.wallpaper});
  final WallpaperEntity wallpaper;

  @override
  ConsumerState<_SetWallpaperSheet> createState() => _SetWallpaperSheetState();
}

class _SetWallpaperSheetState extends ConsumerState<_SetWallpaperSheet> {
  bool _isLoading = false;

  Future<void> _set(WallpaperTarget target) async {
    setState(() => _isLoading = true);

    final result = await SetWallpaperUseCase(
      ref.read(wallpaperRepositoryProvider),
    ).call(imageUrl: widget.wallpaper.fullUrl, target: target);

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case Err(:final failure):
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_failureMessage(failure)),
            backgroundColor: Colors.red,
          ),
        );
      case Success():
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wallpaper set successfully!')),
        );
        ref.read(interstitialAdHelperProvider).show();
    }
  }

  String _failureMessage(Failure failure) => switch (failure) {
        UnexpectedFailure(:final message) => message,
        _ => 'Failed to set wallpaper.',
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              'Set Wallpaper As',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: CircularProgressIndicator(),
            )
          else ...[
            ListTile(
              leading: Icon(Icons.home_rounded, color: colorScheme.primary),
              title: const Text('Home Screen'),
              subtitle: const Text('Apply to the home screen'),
              onTap: () => _set(WallpaperTarget.homeScreen),
            ),
            ListTile(
              leading: Icon(Icons.lock_rounded, color: colorScheme.primary),
              title: const Text('Lock Screen'),
              subtitle: const Text('Apply to the lock screen'),
              onTap: () => _set(WallpaperTarget.lockScreen),
            ),
            ListTile(
              leading: Icon(Icons.layers_rounded, color: colorScheme.primary),
              title: const Text('Both Screens'),
              subtitle: const Text('Apply to home and lock screen'),
              onTap: () => _set(WallpaperTarget.both),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
