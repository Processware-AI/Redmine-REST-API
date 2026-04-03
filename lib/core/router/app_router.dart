import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/issues/screens/issue_detail_screen.dart';
import '../../features/issues/screens/issue_form_screen.dart';
import '../../features/issues/screens/issues_screen.dart';
import '../../features/members/screens/members_screen.dart';
import '../../features/projects/screens/project_detail_screen.dart';
import '../../features/projects/screens/projects_screen.dart';
import '../../features/time_entries/screens/time_entries_screen.dart';
import '../../features/time_entries/screens/time_entry_form_screen.dart';
import '../widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/issues',
            builder: (context, state) => const IssuesScreen(),
          ),
          GoRoute(
            path: '/issues/new',
            builder: (context, state) => const IssueFormScreen(),
          ),
          GoRoute(
            path: '/issues/:id',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return IssueDetailScreen(issueId: id);
            },
          ),
          GoRoute(
            path: '/issues/:id/edit',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return IssueFormScreen(issueId: id);
            },
          ),
          GoRoute(
            path: '/projects',
            builder: (context, state) => const ProjectsScreen(),
          ),
          GoRoute(
            path: '/projects/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ProjectDetailScreen(projectId: id);
            },
          ),
          GoRoute(
            path: '/projects/:id/members',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return MembersScreen(projectId: id);
            },
          ),
          GoRoute(
            path: '/time-entries',
            builder: (context, state) => const TimeEntriesScreen(),
          ),
          GoRoute(
            path: '/time-entries/new',
            builder: (context, state) => const TimeEntryFormScreen(),
          ),
          GoRoute(
            path: '/time-entries/:id/edit',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return TimeEntryFormScreen(timeEntryId: id);
            },
          ),
        ],
      ),
    ],
  );
});
