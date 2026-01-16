import 'package:finance/core/services/secure_storage_service.dart';
import 'package:finance/features/auth/presentation/login_screen.dart';
import 'package:finance/features/chat/presentation/chat_screen.dart';
import 'package:finance/features/dashboard/presentation/dashboard_screen.dart';
import 'package:finance/features/goals/presentation/goals_screen.dart';
import 'package:finance/features/home/presentation/home_screen.dart';
import 'package:finance/features/home/presentation/shell_screen.dart';
import 'package:finance/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final _shellNavigatorDashKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellDash');
final _shellNavigatorGoalsKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellGoals');
final _shellNavigatorChatKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellChat');
final _shellNavigatorSettingsKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellSettings');

@riverpod
GoRouter router(RouterRef ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      // Check for API key
      final apiKey = await ref.read(secureStorageServiceProvider).getApiKey();
      final isLoggingIn = state.uri.path == '/login';

      // If no key and not on login page, go to login
      if (apiKey == null && !isLoggingIn) return '/login';

      // If have key and on login page, go home
      if (apiKey != null && isLoggingIn) return '/';

      return null;
    },
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Home
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          // Dashboard
          StatefulShellBranch(
            navigatorKey: _shellNavigatorDashKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: DashboardScreen()),
              ),
            ],
          ),
          // Goals
          StatefulShellBranch(
            navigatorKey: _shellNavigatorGoalsKey,
            routes: [
              GoRoute(
                path: '/goals',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: GoalsScreen()),
              ),
            ],
          ),
          // Chat
          StatefulShellBranch(
            navigatorKey: _shellNavigatorChatKey,
            routes: [
              GoRoute(
                path: '/chat',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ChatScreen()),
              ),
            ],
          ),
          // Settings
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSettingsKey,
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
