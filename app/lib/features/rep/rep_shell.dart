import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import 'rep_providers.dart';
import 'widgets/rep_ui.dart';

/// Bottom navigation: Home, Stores, Tasks, Sync (plan 10; Stitch screens 2, 3, 11, 12).
class RepShell extends ConsumerWidget {
  const RepShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const tabs = ['/home', '/stores', '/tasks', '/sync'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncControllerProvider); // keeps the sync triggers alive while signed in
    final l = context.l;
    final index = tabs.indexWhere((t) => location.startsWith(t)).clamp(0, 3);
    final items = [
      (Icons.home_rounded, Icons.home_outlined, l.repTabHome),
      (Icons.storefront, Icons.storefront_outlined, l.repTabStores),
      (Icons.task_alt, Icons.task_alt_outlined, l.repTabTasks),
      (Icons.water_drop, Icons.water_drop_outlined, l.repTabSync),
    ];
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: RepTabBar(items: items, index: index, onSelect: (i) => context.go(tabs[i])),
    );
  }
}

/// The phone's bottom navigation (rep and manager tabs); items are (selected icon, icon, label).
class RepTabBar extends StatelessWidget {
  const RepTabBar({super.key, required this.items, required this.index, required this.onSelect});

  final List<(IconData, IconData, String)> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: BrandTokens.ink2,
          border: Border(top: BorderSide(color: BrandTokens.line, width: RepTokens.border)),
        ),
        padding: EdgeInsets.fromLTRB(RepTokens.md, RepTokens.sm, RepTokens.md, RepTokens.sm + MediaQuery.paddingOf(context).bottom),
        child: Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: RepTokens.xs),
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                label: items[i].$3,
                child: GestureDetector(
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: RepTokens.motion,
                    padding: const EdgeInsets.symmetric(vertical: RepTokens.xs),
                    decoration: i == index
                        ? repBox(color: BrandTokens.yellow, radius: RepTokens.radiusControl)
                        : BoxDecoration(borderRadius: BorderRadius.circular(RepTokens.radiusControl), border: Border.all(color: Colors.transparent, width: 2)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(i == index ? items[i].$1 : items[i].$2, size: 24, color: i == index ? BrandTokens.line : BrandTokens.mute),
                      const SizedBox(height: 2),
                      Text(items[i].$3, style: RepText.labelSm(i == index ? BrandTokens.line : BrandTokens.mute)),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ]),
      );
}

/// Scrollable page body with the design's 16px margins and room under the content.
class RepPage extends StatelessWidget {
  const RepPage({super.key, required this.children, this.header, this.onRefresh});

  final Widget? header;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, RepTokens.xl),
      children: [
        if (header != null) ...[header!, const SizedBox(height: RepTokens.section)],
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: RepTokens.section), children[i]],
      ],
    );
    return onRefresh == null ? list : RefreshIndicator(color: BrandTokens.yellow, backgroundColor: BrandTokens.ink2, onRefresh: onRefresh!, child: list);
  }
}
