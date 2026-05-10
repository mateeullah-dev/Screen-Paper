import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/home/presentation/screens/home_screen.dart';
import '../features/wallpaper/presentation/screens/saved_wallpapers_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_detail_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_screen.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const wallpapers = '/';
  static const home = '/home';
  static const wallpaperDetail = '/wallpapers/detail';
  static const savedWallpapers = '/wallpapers/saved';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.wallpapers,
    // debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallpapers,
        builder: (context, state) => const WallpaperScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallpaperDetail,
        builder: (context, state) {
          final args = state.extra as WallpaperDetailArgs?;
          if (args == null) return const WallpaperScreen();
          return WallpaperDetailScreen(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.savedWallpapers,
        builder: (context, state) => const SavedWallpapersScreen(),
      ),
    ],
  );
}
