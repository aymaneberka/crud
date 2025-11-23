import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'presentation/auth/login_page.dart';
import 'presentation/auth/register_page.dart';
import 'presentation/board/board_page.dart';
import 'presentation/settings/settings_page.dart';
import 'presentation/stats/stats_page.dart';
import 'presentation/task_details/task_details_page.dart';
import 'presentation/task_editor/task_editor_page.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/board/tasks_cubit.dart';
import 'presentation/settings/settings_cubit.dart';
import 'presentation/stats/stats_cubit.dart';

class AppRouter {
  final AuthCubit authCubit;
  final TasksCubit tasksCubit;
  final SettingsCubit settingsCubit;
  final StatsCubit statsCubit;

  late final GoRouter router;

  AppRouter({
    required this.authCubit,
    required this.tasksCubit,
    required this.settingsCubit,
    required this.statsCubit,
  }) {
    final rootNavigatorKey = GlobalKey<NavigatorState>();
    final shellNavigatorKey = GlobalKey<NavigatorState>();

    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/login',
      refreshListenable: GoRouterRefreshStream(authCubit.stream),
      redirect: (context, state) {
        final isAuthed = authCubit.state.isAuthenticated;
        final loggingIn =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';
        if (!isAuthed && !loggingIn) return '/login';
        if (isAuthed && loggingIn) return '/board';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
        ShellRoute(
          navigatorKey: shellNavigatorKey,
          builder: (context, state, child) =>
              HomeShell(location: state.uri.toString(), child: child),
          routes: [
            GoRoute(
              path: '/board',
              builder: (context, state) => const BoardPage(),
            ),
            GoRoute(
              path: '/stats',
              builder: (context, state) => const StatsPage(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: '/task/new',
          builder: (context, state) => const TaskEditorPage(),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailsPage(taskId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: '/task/edit/:id',
          builder: (context, state) =>
              TaskEditorPage(taskId: state.pathParameters['id']),
        ),
      ],
    );
  }
}

class HomeShell extends StatelessWidget {
  final Widget child;
  final String location;

  const HomeShell({super.key, required this.child, required this.location});

  int _currentIndex(String location) {
    if (location.startsWith('/stats')) return 1;
    if (location.startsWith('/settings')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex(location),
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              context.go('/stats');
              break;
            case 2:
              context.go('/settings');
              break;
            default:
              context.go('/board');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            label: 'Board',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListener = () {
      if (hasListeners) notifyListeners();
    };
    _subscription = stream.asBroadcastStream().listen((_) => notifyListener());
  }

  late final Function() notifyListener;
  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
