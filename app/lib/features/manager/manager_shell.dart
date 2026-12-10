import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../rep/rep_shell.dart';
import 'manager_routes.dart';

/// Phone tabs for supervisors and admins (plan 11): Stores, Map, Reps, Summary. Read-only and
/// online-only; no local database or sync runs for them.
class ManagerShell extends StatelessWidget {
  const ManagerShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const tabs = [ManagerRoutes.stores, ManagerRoutes.map, ManagerRoutes.reps, ManagerRoutes.summary];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final index = tabs.indexWhere((t) => location.startsWith(t)).clamp(0, tabs.length - 1);
    final items = [
      (Icons.storefront, Icons.storefront_outlined, l.repTabStores),
      (Icons.map, Icons.map_outlined, l.mgrTabMap),
      (Icons.groups, Icons.groups_outlined, l.mgrTabReps),
      (Icons.insights, Icons.insights_outlined, l.mgrTabSummary),
    ];
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: RepTabBar(items: items, index: index, onSelect: (i) => context.go(tabs[i])),
    );
  }
}
