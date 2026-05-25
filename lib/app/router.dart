import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import 'main_scaffold.dart';
import '../views/auth/auth_screen.dart';
import '../views/dashboard/dashboard_screen.dart';
import '../views/classes/class_detail_screen.dart';
import '../views/sections/section_detail_screen.dart';
import '../views/students/students_library_screen.dart';
import '../views/settings/settings_screen.dart';

// Navigator keys for each branch
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _dashboardNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _studentsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'students');
final _settingsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'settings');

// Helper to refresh router on auth state changes
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  ProviderSubscription? _subscription;

  RouterNotifier(this._ref) {
    _subscription = _ref.listen(
      authProvider,
      (_, _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription?.close();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.uri.path.startsWith('/auth');

      if (!isLoggedIn && !isAuthRoute) return '/auth';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Dashboard
          StatefulShellBranch(
            navigatorKey: _dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'classes/:classId',
                    builder: (context, state) => ClassDetailScreen(
                      classId: state.pathParameters['classId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'sections/:sectionId',
                        builder: (context, state) => SectionDetailScreen(
                          classId: state.pathParameters['classId']!,
                          sectionId: state.pathParameters['sectionId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Branch 1: Students
          StatefulShellBranch(
            navigatorKey: _studentsNavigatorKey,
            routes: [
              GoRoute(
                path: '/students',
                builder: (context, state) => const StudentsLibraryScreen(),
              ),
            ],
          ),
          // Branch 2: Settings
          StatefulShellBranch(
            navigatorKey: _settingsNavigatorKey,
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
