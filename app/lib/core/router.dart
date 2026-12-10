import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/admin/dashboard/dashboard_screen.dart';
import '../features/admin/gallery/gallery_screen.dart';
import '../features/admin/map/map_screen.dart';
import '../features/admin/reports/reports_screen.dart';
import '../features/admin/reps/rep_profile_screen.dart';
import '../features/admin/reps/reps_screen.dart';
import '../features/admin/settings/settings_screen.dart';
import '../features/admin/shell/admin_shell.dart';
import '../features/admin/stores/duplicates_screen.dart';
import '../features/admin/stores/stores_screen.dart';
import '../features/admin/targets/targets_screen.dart';
import '../features/admin/tasks/tasks_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/manager/manager_routes.dart';
import '../features/rep/login_screen.dart';
import '../features/rep/rep_routes.dart';
import 'app_mode.dart';

abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const stores = '/stores';
  static const duplicates = '/stores/duplicates';
  static const map = '/map';
  static const reps = '/reps';
  static String rep(String id) => '/reps/$id';
  static const tasks = '/tasks';
  static const targets = '/targets';
  static const reports = '/reports';
  static const settings = '/settings';
  static const gallery = '/settings/gallery';
}

/// Where to land after sign-in; main() overrides it from a `--route=` launch argument.
final launchRouteProvider = Provider<String>((ref) => ref.watch(appModeProvider) == AppMode.rep ? RepRoutes.home : Routes.dashboard);

/// Rebuilds the router's redirect whenever the session changes.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

NoTransitionPage<void> _page(Widget child, GoRouterState s) => NoTransitionPage(key: s.pageKey, child: child);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionListenable(ref);
  ref.onDispose(refresh.dispose);
  final rep = ref.watch(appModeProvider) == AppMode.rep;
  final root = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: root,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      if (session.isLoading) return loc == Routes.splash ? null : Routes.splash;
      final signedIn = session.value != null;
      if (!signedIn) return loc == Routes.login ? null : Routes.login;
      if (rep) {
        final to = phoneRoleRedirect(session.value!.role, loc);
        if (to != null) return to;
      }
      if (loc == Routes.login || loc == Routes.splash) return ref.read(launchRouteProvider);
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => rep ? const RepLoginScreen() : const LoginScreen()),
      if (rep) ...[...repRoutes(root), ...managerRoutes(root)] else ShellRoute(
        builder: (context, state, child) => AdminShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: Routes.dashboard, pageBuilder: (_, s) => _page(const DashboardScreen(), s)),
          GoRoute(
            path: Routes.stores,
            pageBuilder: (_, s) => _page(StoresScreen(initialStatus: s.uri.queryParameters['status'], initialQuery: s.uri.queryParameters['q']), s),
            routes: [GoRoute(path: 'duplicates', pageBuilder: (_, s) => _page(const DuplicatesScreen(), s))],
          ),
          GoRoute(path: Routes.map, pageBuilder: (_, s) => _page(MapScreen(focusRepId: s.uri.queryParameters['rep']), s)),
          GoRoute(
            path: Routes.reps,
            pageBuilder: (_, s) => _page(RepsScreen(initialQuery: s.uri.queryParameters['q']), s),
            routes: [GoRoute(path: ':id', pageBuilder: (_, s) => _page(RepProfileScreen(repId: s.pathParameters['id']!), s))],
          ),
          GoRoute(path: Routes.tasks, pageBuilder: (_, s) => _page(TasksScreen(newForRep: s.uri.queryParameters['new_for'], repFilter: s.uri.queryParameters['rep']), s)),
          GoRoute(path: Routes.targets, pageBuilder: (_, s) => _page(const TargetsScreen(), s)),
          GoRoute(path: Routes.reports, pageBuilder: (_, s) => _page(const ReportsScreen(), s)),
          GoRoute(
            path: Routes.settings,
            pageBuilder: (_, s) => _page(const SettingsScreen(), s),
            routes: [GoRoute(path: 'gallery', pageBuilder: (_, s) => _page(const GalleryScreen(), s))],
          ),
        ],
      ),
    ],
  );
});
