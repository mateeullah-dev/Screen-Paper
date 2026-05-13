import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/auth/domain/entities/auth_state.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/email_verification_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/sign_up_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/subscription/presentation/screens/paywall_screen.dart';
import '../features/subscription/presentation/screens/subscription_management_screen.dart';
import '../features/wallpaper/presentation/screens/saved_wallpapers_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_detail_screen.dart';
import '../features/wallpaper/presentation/screens/wallpaper_screen.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const wallpapers = '/';
  static const home = '/home';
  static const wallpaperDetail = '/wallpapers/detail';
  static const savedWallpapers = '/wallpapers/saved';

  static const login = '/auth/login';
  static const signUp = '/auth/signup';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyEmail = '/auth/verify-email';

  static const paywall = '/subscription/paywall';
  static const subscriptionManage = '/subscription/manage';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final listenable = _AuthStateListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.wallpapers,
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final location = state.uri.path;
      final isOnAuthRoute = location.startsWith('/auth');

      if (authState is AsyncLoading) return null;

      final authValue = authState.valueOrNull;

      final isOnSubscriptionRoute = location.startsWith('/subscription');
      if (authValue is AuthUnauthenticated && !isOnAuthRoute && !isOnSubscriptionRoute) {
        return AppRoutes.login;
      }
      if (authValue is AuthAuthenticated && isOnAuthRoute) {
        return AppRoutes.wallpapers;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return EmailVerificationScreen(email: email);
        },
      ),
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
      GoRoute(
        path: AppRoutes.paywall,
        builder: (context, state) => const PaywallScreen(),
      ),
      GoRoute(
        path: AppRoutes.subscriptionManage,
        builder: (context, state) => const SubscriptionManagementScreen(),
      ),
    ],
  );
}

class _AuthStateListenable with ChangeNotifier {
  _AuthStateListenable(Ref ref) {
    ref.listen(authNotifierProvider, (prev, next) => notifyListeners());
  }
}
