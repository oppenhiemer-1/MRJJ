import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../rep/rep_routes.dart';
import 'manager_map_screen.dart';
import 'manager_reps_screen.dart';
import 'manager_shell.dart';
import 'manager_store_detail_screen.dart';
import 'manager_stores_screen.dart';
import 'manager_summary_screen.dart';

abstract final class ManagerRoutes {
  static const root = '/manager';
  static const stores = '/manager/stores';
  static const map = '/manager/map';
  static const reps = '/manager/reps';
  static const summary = '/manager/summary';
  static String store(String id) => '/manager/stores/$id';
  static String mapForRep(String repId) => '$map?rep=$repId';
}

/// On the phone, supervisors and admins only see the read-only manager tabs and reps only the
/// rep tabs (plan 11). Returns where to go instead of [location], or null to stay.
String? phoneRoleRedirect(Role role, String location) {
  final manager = location == ManagerRoutes.root || location.startsWith('${ManagerRoutes.root}/');
  if (role == Role.rep) return manager ? RepRoutes.home : null;
  return manager ? null : ManagerRoutes.stores;
}

NoTransitionPage<void> _tab(Widget child, GoRouterState s) => NoTransitionPage(key: s.pageKey, child: child);

/// Stores, Map, Reps and Summary tabs; store detail covers the shell.
List<RouteBase> managerRoutes(GlobalKey<NavigatorState> root) => [
      ShellRoute(
        builder: (context, state, child) => ManagerShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: ManagerRoutes.stores,
            pageBuilder: (_, s) => _tab(const ManagerStoresScreen(), s),
            routes: [
              GoRoute(path: ':id', parentNavigatorKey: root, builder: (_, s) => ManagerStoreDetailScreen(storeId: s.pathParameters['id']!)),
            ],
          ),
          GoRoute(path: ManagerRoutes.map, pageBuilder: (_, s) => _tab(ManagerMapScreen(focusRepId: s.uri.queryParameters['rep']), s)),
          GoRoute(path: ManagerRoutes.reps, pageBuilder: (_, s) => _tab(const ManagerRepsScreen(), s)),
          GoRoute(path: ManagerRoutes.summary, pageBuilder: (_, s) => _tab(const ManagerSummaryScreen(), s)),
        ],
      ),
    ];
