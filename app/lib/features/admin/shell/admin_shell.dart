import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/router.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/admin_api.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_icon.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/status_pill.dart';
import 'version_gate.dart';

/// Desktop shell from the Figma frames: workspace on the start side… in RTL the 232px sidebar
/// sits on the right, the 80px top bar spans the workspace.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Row(children: [
          _Sidebar(location: location),
          Expanded(
            child: Column(children: [
              const UpdateBanner(),
              const _TopBar(),
              Expanded(child: child),
            ]),
          ),
        ]),
      );
}

class _NavItem {
  const _NavItem(this.route, this.icon, this.label);
  final String route;
  final String icon;
  final String Function(L10n) label;
}

final _nav = <_NavItem>[
  _NavItem(Routes.dashboard, 'dashboard', (l) => l.navDashboard),
  _NavItem(Routes.stores, 'stores', (l) => l.navStores),
  _NavItem(Routes.map, 'map', (l) => l.navMap),
  _NavItem(Routes.reps, 'reps', (l) => l.navReps),
  _NavItem(Routes.tasks, 'tasks', (l) => l.navTasks),
  _NavItem(Routes.targets, 'targets', (l) => l.navTargets),
  _NavItem(Routes.reports, 'reports', (l) => l.navReports),
  _NavItem(Routes.settings, 'settings', (l) => l.navSettings),
];

/// Server health polled for the sidebar footer status line.
final healthProvider = StreamProvider<bool>((ref) async* {
  final api = ref.watch(adminApiProvider);
  while (true) {
    try {
      await api.appVersion('windows');
      yield true;
    } catch (_) {
      yield false;
    }
    await Future<void>.delayed(const Duration(seconds: 30));
  }
});

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location});

  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final user = ref.watch(sessionProvider).value;
    final healthy = ref.watch(healthProvider).value ?? true;
    final version = ref.watch(installedVersionProvider).value ?? '';
    return Container(
      width: BrandTokens.sidebarWidth,
      color: BrandTokens.ink2,
      padding: const EdgeInsets.fromLTRB(BrandTokens.sidebarPadH, 30, BrandTokens.sidebarPadH, BrandTokens.s24),
      child: Column(children: [
        SizedBox(width: 188, height: 74, child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain)),
        const SizedBox(height: BrandTokens.s10),
        Text(l.tagline, style: BrandText.caption()),
        const SizedBox(height: BrandTokens.s10 + 30),
        for (final item in _nav) ...[
          _NavTile(
            item: item,
            active: item.route == Routes.dashboard ? location == item.route : location.startsWith(item.route),
          ),
          const SizedBox(height: BrandTokens.navGap),
        ],
        const Spacer(),
        SizedBox(
          width: BrandTokens.navItemWidth,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DotLabel(label: healthy ? l.systemsOk : l.systemsDown, color: healthy ? BrandTokens.success : BrandTokens.danger),
            const SizedBox(height: BrandTokens.s10),
            Text(l.versionLine(version), style: BrandText.micro()),
            const SizedBox(height: BrandTokens.s10),
            if (user != null) Text('${user.fullName} • ${context.roleLabel(user.role.name)}', style: BrandText.caption(), overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.active});

  final _NavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) => Material(
        color: active ? BrandTokens.yellow : Colors.transparent,
        borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
        child: InkWell(
          borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
          hoverColor: BrandTokens.ink3,
          onTap: () => context.go(item.route),
          child: SizedBox(
            width: BrandTokens.navItemWidth,
            height: BrandTokens.navItemHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 14),
              child: Row(children: [
                BrandIcon(item.icon, size: 20, color: active ? BrandTokens.ink : null),
                const SizedBox(width: BrandTokens.s10),
                Text(item.label(context.l), style: BrandText.nav(active ? BrandTokens.ink : BrandTokens.mute)),
              ]),
            ),
          ),
        ),
      );
}

/// Pending-approval count for the bell in the top bar.
/// Largest number the bell badge shows before switching to "99+".
const _badgeCap = 99;

final pendingCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final c = await ref.watch(adminApiProvider).storeCount(const StoreFilter(status: 'pending'));
  return c.pending;
});

class _TopBar extends ConsumerStatefulWidget {
  const _TopBar();

  @override
  ConsumerState<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends ConsumerState<_TopBar> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final user = ref.watch(sessionProvider).value;
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: (now.weekday + 1) % 7));
    return Container(
      height: BrandTokens.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: BrandTokens.pagePadH),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.ink3))),
      child: Row(children: [
        const Spacer(),
        SizedBox(
          width: 440,
          child: SearchInput(
            hint: l.topSearchHint,
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), () {
                if (v.trim().isNotEmpty && mounted) context.go(Uri(path: Routes.stores, queryParameters: {'q': v.trim()}).toString());
              });
            },
          ),
        ),
        const SizedBox(width: 22),
        Container(
          width: 280,
          height: 40,
          decoration: BoxDecoration(color: BrandTokens.ink2, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const BrandIcon('calendar', size: 20),
            const SizedBox(width: BrandTokens.s10),
            Text(l.dateRange(context.dateShort(weekStart), context.date(now)), style: BrandText.cell()),
          ]),
        ),
        const SizedBox(width: 22),
        Tooltip(
          message: l.pendingApprovalsTip(context.n(pending)),
          child: InkWell(
            borderRadius: BorderRadius.circular(BrandTokens.radiusField),
            onTap: () => context.go('${Routes.stores}?status=pending'),
            child: Padding(
              padding: const EdgeInsets.all(BrandTokens.s6),
              child: Badge(
                isLabelVisible: pending > 0,
                backgroundColor: BrandTokens.orange,
                textColor: BrandTokens.ink,
                // Full count is in the tooltip; the badge stays icon-sized.
                label: Text(pending > _badgeCap ? '${context.n(_badgeCap)}+' : context.n(pending)),
                child: const BrandIcon('bell', size: 20),
              ),
            ),
          ),
        ),
        const SizedBox(width: 22),
        PopupMenuButton<String>(
          tooltip: '',
          position: PopupMenuPosition.under,
          onSelected: (v) {
            if (v == 'lang') {
              ref.read(localeProvider.notifier).set(Locale(context.isAr ? 'en' : 'ar'));
            } else if (v == 'logout') {
              ref.read(sessionProvider.notifier).logout();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'lang', child: Text(l.language, style: BrandText.body())),
            PopupMenuItem(value: 'logout', child: Text(l.logout, style: BrandText.body(BrandTokens.danger))),
          ],
          child: Row(children: [
            const BrandIcon('user', size: 26),
            const SizedBox(width: 22),
            Text(user?.fullName ?? '', style: BrandText.bodyStrong()),
            const SizedBox(width: 22),
            const BrandIcon('chevron_down', size: 20),
          ]),
        ),
      ]),
    );
  }
}
