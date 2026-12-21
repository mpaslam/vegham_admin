import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/dashboard/ui/coming_soon_screen.dart';
import '../../features/dashboard/ui/dashboard_screen.dart';
import '../../features/owners/ui/owners_screen.dart';
import '../../features/products/ui/products_screen.dart';
import '../../features/shops/ui/shops_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isLoggingIn = state.matchedLocation == '/login';

      if (authState is AuthInitial) {
        return null;
      }

      if (authState is AuthAuthenticated) {
        return isLoggingIn ? '/dashboard' : null;
      }

      return isLoggingIn ? null : '/login';
    },
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: DashboardScreen()),
      ),
      GoRoute(
        path: '/shops',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ShopsScreen()),
      ),
      GoRoute(
        path: '/products',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ProductsScreen()),
      ),
      GoRoute(
        path: '/owners',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: OwnersScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => const NoTransitionPage(
          child: ComingSoonScreen(
            title: 'Settings',
            subtitle: 'Configure admin panel and platform preferences.',
            icon: Icons.settings_outlined,
          ),
        ),
      ),
    ],
  );
}
