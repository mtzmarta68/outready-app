import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/main_shell.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/conditions/conditions_screen.dart';
import '../screens/advisor/advisor_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/map/map_screen.dart';

class AppRouter {
  static final _routerKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _routerKey,
    initialLocation: '/splash',
    refreshListenable: _AuthNotifier(),
    redirect: (context, state) {
      final auth   = context.read<AuthProvider>();
      final onAuth = state.matchedLocation == '/login'  ||
                     state.matchedLocation == '/register' ||
                     state.matchedLocation == '/splash';

      if (auth.status == AuthStatus.unknown) return null;

      if (auth.status == AuthStatus.unauthenticated && !onAuth) {
        return '/login';
      }

      if (auth.status == AuthStatus.authenticated && onAuth) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path:    '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path:    '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path:    '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path:    '/home',
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path:    '/conditions',
            builder: (_, __) => const ConditionsScreen(),
          ),
          GoRoute(
            path:    '/advisor',
            builder: (_, __) => const AdvisorScreen(),
          ),
          GoRoute(
            path:    '/history',
            builder: (_, __) => const HistoryScreen(),
          ),
          GoRoute(
            path:    '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
          GoRoute(
            path:    '/map',
            builder: (_, __) => const MapScreen(),
          ),
        ],
      ),
    ],
  );
}

class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier();
}