import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'add_store/add_store_screen.dart';
import 'home_screen.dart';
import 'rep_shell.dart';
import 'store_detail_screen.dart';
import 'store_map_screen.dart';
import 'stores_screen.dart';
import 'sync_screen.dart';
import 'tasks_screen.dart';
import 'visit_screen.dart';

abstract final class RepRoutes {
  static const home = '/home';
  static const stores = '/stores';
  static const tasks = '/tasks';
  static const sync = '/sync';
  static const newStore = '/stores/new';
  static const map = '/stores/map';
  static String store(String id) => '/stores/$id';
  static String visit(String id) => '/visit/$id';
}

NoTransitionPage<void> _tab(Widget child, GoRouterState s) => NoTransitionPage(key: s.pageKey, child: child);

/// Tabs live in the shell; store, add-store, map and visit screens cover it (plan 10).
List<RouteBase> repRoutes(GlobalKey<NavigatorState> root) => [
      ShellRoute(
        builder: (context, state, child) => RepShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: RepRoutes.home, pageBuilder: (_, s) => _tab(const RepHomeScreen(), s)),
          GoRoute(
            path: RepRoutes.stores,
            pageBuilder: (_, s) => _tab(const RepStoresScreen(), s),
            routes: [
              GoRoute(path: 'new', parentNavigatorKey: root, builder: (_, _) => const AddStoreScreen()),
              GoRoute(path: 'map', parentNavigatorKey: root, builder: (_, _) => const StoreMapScreen()),
              GoRoute(path: ':id', parentNavigatorKey: root, builder: (_, s) => StoreDetailScreen(storeId: s.pathParameters['id']!)),
            ],
          ),
          GoRoute(path: RepRoutes.tasks, pageBuilder: (_, s) => _tab(const RepTasksScreen(), s)),
          GoRoute(path: RepRoutes.sync, pageBuilder: (_, s) => _tab(const SyncScreen(), s)),
        ],
      ),
      GoRoute(path: '/visit/:id', parentNavigatorKey: root, builder: (_, s) => VisitScreen(visitId: s.pathParameters['id']!)),
    ];
