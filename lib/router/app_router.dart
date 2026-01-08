import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/logger.dart';
import '../presentation/auth/providers/auth_state.dart';
import '../presentation/auth/providers/auth_state_provider.dart';
import '../presentation/auth/screens/login_screen.dart';
import '../presentation/auth/screens/register_screen.dart';
import '../presentation/onboarding/screens/onboarding_screen.dart';
import '../presentation/feed/screens/feed_screen.dart';
import '../presentation/common/screens/splash_screen.dart';

/// Route names
abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboarding = '/onboarding';
  static const String feed = '/feed';
  static const String feedDetail = '/feed/:id';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String bookmarks = '/bookmarks';
  static const String search = '/search';
}

/// Router provider with authentication-based redirects
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(ref),
    redirect: (context, state) {
      final currentPath = state.uri.path;
      AppLogger.debug('Router redirect called for path: $currentPath, auth state: ${authState.runtimeType}');

      // Check auth state for redirects
      return authState.when(
        initial: () {
          // Still loading, stay on splash
          if (currentPath != AppRoutes.splash) {
            return AppRoutes.splash;
          }
          return null;
        },
        loading: () {
          // Keep current location during loading
          return null;
        },
        authenticated: (user, onboardingCompleted) {
          AppLogger.debug('Router: User is authenticated, onboarding completed: $onboardingCompleted, current path: $currentPath');
          // User is authenticated
          final isAuthRoute = currentPath == AppRoutes.login ||
              currentPath == AppRoutes.register;

          // Redirect from splash screen to appropriate destination
          if (currentPath == AppRoutes.splash) {
            if (!onboardingCompleted) {
              AppLogger.debug('Router: Redirecting from splash to onboarding');
              return AppRoutes.onboarding;
            }
            AppLogger.debug('Router: Redirecting from splash to feed');
            return AppRoutes.feed;
          }

          // Redirect from auth routes to appropriate destination
          if (isAuthRoute) {
            if (!onboardingCompleted) {
              AppLogger.debug('Router: Redirecting from auth route to onboarding');
              return AppRoutes.onboarding;
            }
            AppLogger.debug('Router: Redirecting from auth route to feed');
            return AppRoutes.feed;
          }

          // If on onboarding but already completed, go to feed
          if (currentPath == AppRoutes.onboarding && onboardingCompleted) {
            AppLogger.debug('Router: Onboarding already completed, redirecting to feed');
            return AppRoutes.feed;
          }

          AppLogger.debug('Router: No redirect needed');
          return null;
        },
        unauthenticated: () {
          AppLogger.debug('Router: User is unauthenticated, current path: $currentPath');
          // User is not authenticated
          final isPublicRoute = currentPath == AppRoutes.login ||
              currentPath == AppRoutes.register ||
              currentPath == AppRoutes.splash;

          if (!isPublicRoute) {
            AppLogger.debug('Router: Not a public route, redirecting to login');
            return AppRoutes.login;
          }

          // If on splash and unauthenticated, go to login
          if (currentPath == AppRoutes.splash) {
            AppLogger.debug('Router: On splash and unauthenticated, redirecting to login');
            return AppRoutes.login;
          }

          AppLogger.debug('Router: No redirect needed');
          return null;
        },
        error: (message, fieldErrors) {
          // On error, redirect to login
          final isAuthRoute = currentPath == AppRoutes.login ||
              currentPath == AppRoutes.register;

          if (!isAuthRoute) {
            return AppRoutes.login;
          }

          return null;
        },
      );
    },
    routes: [
      // Splash screen
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Main app routes (protected)
      GoRoute(
        path: AppRoutes.feed,
        name: 'feed',
        builder: (context, state) => const FeedScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.feed),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Stream to listen for auth state changes and refresh router
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(this._ref) {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      notifyListeners();
    });
  }

  final Ref _ref;
}
