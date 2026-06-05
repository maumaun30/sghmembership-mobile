import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/signin_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/card/presentation/qr_card_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/privileges/presentation/privileges_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/promotions/presentation/promotions_screen.dart';
import '../../features/rewards/presentation/rewards_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/stores/presentation/stores_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/transactions/presentation/points_history_screen.dart';

/// Bridges Riverpod auth state to go_router's [refreshListenable].
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this.ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh(ref);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider).status;
      final loc = state.matchedLocation;

      // While bootstrapping, stay put (a splash is rendered by the app).
      if (auth == AuthStatus.unknown) return null;

      final loggingIn = loc == '/welcome' || loc == '/signin';

      if (auth == AuthStatus.unauthenticated) {
        return loggingIn ? null : '/welcome';
      }
      // Authenticated users shouldn't sit on auth screens.
      if (loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),

      // Authenticated shell with bottom navigation.
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/card', builder: (_, __) => const QrCardScreen()),
          GoRoute(path: '/history', builder: (_, __) => const PointsHistoryScreen()),
          GoRoute(path: '/privileges', builder: (_, __) => const PrivilegesScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Secondary authenticated screens (pushed over the shell, own back button).
      GoRoute(path: '/promotions', builder: (_, __) => const PromotionsScreen()),
      GoRoute(path: '/stores', builder: (_, __) => const StoresScreen()),
      GoRoute(path: '/rewards', builder: (_, __) => const RewardsScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
    ],
  );
});
