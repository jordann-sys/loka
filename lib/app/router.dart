import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/route_paths.dart';
import '../core/widgets/loka_scaffold_shell.dart';
import '../core/widgets/loka_state_views.dart';
import '../features/authentication/domain/auth_state.dart';
import '../features/authentication/presentation/auth_controller.dart';
import '../features/authentication/presentation/forgot_password_screen.dart';
import '../features/authentication/presentation/login_screen.dart';
import '../features/authentication/presentation/register_screen.dart';
import '../features/chat/presentation/chat_room_screen.dart';
import '../features/chat/presentation/chat_screen.dart';
import '../features/friends/presentation/friends_screen.dart';
import '../features/home/presentation/home_map_screen.dart';
import '../features/home/presentation/location_history_screen.dart';
import '../features/home/presentation/saved_places_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/safety/presentation/emergency_tracking_screen.dart';
import '../features/safety/presentation/safety_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(authRouterNotifierProvider);

  return GoRouter(
    initialLocation: RoutePaths.home,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');
      final isSplash = location == '/splash';

      if (authState.status == AuthStatus.initializing) {
        return isSplash ? null : '/splash';
      }

      if (!authState.isAuthenticated) {
        return isAuthRoute ? null : RoutePaths.login;
      }

      if (isAuthRoute || isSplash) {
        return RoutePaths.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.savedPlaces,
        builder: (context, state) => const SavedPlacesScreen(),
      ),
      GoRoute(
        path: RoutePaths.locationHistory,
        builder: (context, state) => const LocationHistoryScreen(),
      ),
      GoRoute(
        path: '${RoutePaths.chat}/:conversationId',
        builder: (context, state) {
          final id = state.pathParameters['conversationId'] ?? '';
          return ChatRoomScreen(conversationId: id);
        },
      ),
      GoRoute(
        path: '${RoutePaths.emergencyTracking}/:eventId',
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return EmergencyTrackingScreen(eventId: eventId);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return LokaScaffoldShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomeMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.friends,
                builder: (context, state) => const FriendsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.chat,
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.safety,
                builder: (context, state) => const SafetyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: LokaLoadingView(
        message: 'Starting ${AppConstants.appName}...',
      ),
    );
  }
}
