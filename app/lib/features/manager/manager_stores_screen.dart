import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../rep/widgets/rep_ui.dart';
import 'manager_providers.dart';
import 'manager_routes.dart';
import 'widgets/manager_ui.dart';

/// Manager Stores tab (plan 11): search, the rep app's filter chips, read-only store cards
/// paged from the server as the list scrolls.
class ManagerStoresScreen extends ConsumerStatefulWidget {
  const ManagerStoresScreen({super.key});

  @override
  ConsumerState<ManagerStoresScreen> createState() => _ManagerStoresScreenState();
}

class _ManagerStoresScreenState extends ConsumerState<ManagerStoresScreen> {
  late final _search = TextEditingController(text: ref.read(managerStoreFilterProvider).q);
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) ref.read(managerStoresProvider.notifier).loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => ref.read(managerStoreFilterProvider.notifier).setText(v.trim()));
  }

  Future<void> _pick<T>(String title, T? selected, List<(T?, String)> options, void Function(T?) set) async {
    final picked = await showRepPicker<T>(context, title: title, selected: selected, options: options);
    if (picked != null) set(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final f = ref.watch(managerStoreFilterProvider);
    final q = ref.read(managerStoreFilterProvider.notifier);
    final pages = ref.watch(managerStoresProvider);
    final count = ref.watch(managerStoreCountProvider).value;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final days = ref.watch(staleDaysProvider);
    final chipsOn = f.status != null || f.sizeCode != null || f.categoryCode != null || f.benchmark != null || f.staleDays != null;

    List<(String?, String)> options(String kind, String all) => [(null, all), for (final o in lookups.ofKind(kind)) (o.code, o.label(ar))];
    Widget chip(String label, bool selected, VoidCallback onTap) => RepChip(label: label, selected: selected, onTap: onTap);
    Widget picker(String label, bool selected, VoidCallback onTap) => RepChip(label: label, selected: selected, onTap: onTap, icon: Icons.keyboard_arrow_down);
    const gap = SizedBox(width: RepTokens.sm);

    final header = SliverPadding(
      padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
      sliver: SliverList.list(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Text(l.mgrStoresTitle, style: RepText.headlineLg())),
          if (count != null) Text(l.mgrStoreCount(context.n(count)), style: RepText.label(BrandTokens.yellow)),
        ]),
        const SizedBox(height: RepTokens.lg),
        ManagerSearchField(controller: _search, hint: l.repSearchStores, onChanged: _onSearch),
        const SizedBox(height: RepTokens.lg),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            chip(l.all, !chipsOn, q.clearChips),
            gap,
            for (final s in const ['approved', 'pending', 'rejected']) ...[chip(context.statusLabel(s), f.status == s, () => q.toggleStatus(s)), gap],
            chip(l.repBenchmark, f.benchmark == true, q.toggleBenchmark),
          ]),
        ),
        const SizedBox(height: RepTokens.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            picker(
              f.sizeCode == null ? l.allSizes : lookups.label('store_size', f.sizeCode!, ar),
              f.sizeCode != null,
              () => _pick(l.repStoreSize, f.sizeCode, options('store_size', l.allSizes), q.setSize),
            ),
            gap,
            picker(
              f.categoryCode == null ? l.allCategories : lookups.label('store_category', f.categoryCode!, ar),
              f.categoryCode != null,
              () => _pick(l.repCategory, f.categoryCode, options('store_category', l.allCategories), q.setCategory),
            ),
            gap,
            picker(
              f.staleDays == null ? l.anyVisit : l.staleFilter(context.n(f.staleDays!)),
              f.staleDays != null,
              () => _pick<int>(l.colLastVisit, f.staleDays, [(null, l.anyVisit), (days, l.staleFilter(context.n(days)))], q.setStaleDays),
            ),
          ]),
        ),
        const SizedBox(height: RepTokens.lg),
        if (pages.hasError && pages.hasValue) ...[ManagerStaleBanner(error: pages.error!), const SizedBox(height: RepTokens.md)],
      ]),
    );

    final Widget body;
    if (!pages.hasValue) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: managerAsync(pages, data: (_) => const SizedBox.shrink(), onRetry: () => ref.invalidate(managerStoresProvider)),
      );
    } else {
      final p = pages.requireValue;
      body = p.items.isEmpty
          ? SliverToBoxAdapter(child: RepEmpty(text: f.isEmpty ? l.mgrNoStores : l.repNoMatchingStores, icon: Icons.storefront_outlined))
          : SliverPadding(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, 0, RepTokens.margin, RepTokens.xl),
              sliver: SliverList.separated(
                itemCount: p.items.length + (p.hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: RepTokens.md),
                itemBuilder: (context, i) => i < p.items.length
                    ? ManagerStoreCard(row: p.items[i], lookups: lookups)
                    : _MoreRow(pages: p, onRetry: ref.read(managerStoresProvider.notifier).loadMore),
              ),
            );
    }

    return RefreshIndicator(
      color: BrandTokens.yellow,
      backgroundColor: BrandTokens.ink2,
      onRefresh: () async {
        ref.invalidate(managerStoreCountProvider);
        await ref.refresh(managerStoresProvider.future).catchError((_) => const StorePages([], null));
      },
      child: CustomScrollView(controller: _scroll, physics: const AlwaysScrollableScrollPhysics(), slivers: [header, body]),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.pages, required this.onRetry});

  final StorePages pages;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (pages.moreError != null && !pages.loadingMore) {
      return Center(child: RepButton(label: context.l.retry, icon: Icons.refresh, expand: false, kind: RepButtonKind.dark, onPressed: onRetry));
    }
    return const Padding(
      padding: EdgeInsets.all(RepTokens.md),
      child: Center(child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2, color: BrandTokens.yellow))),
    );
  }
}

/// Read-only store card: name, benchmark, status, area, size, rep and last visit.
class ManagerStoreCard extends StatelessWidget {
  const ManagerStoreCard({super.key, required this.row, required this.lookups});

  final StoreRow row;
  final List<LookupOption> lookups;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final area = [row.territory(ar), if ((row.address ?? '').isNotEmpty) row.address!].join(' • ');
    return RepCard(
      onTap: () => context.push(ManagerRoutes.store(row.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(row.name, style: RepText.titleLg()),
                if (row.isBenchmark) RepPill(label: l.repBenchmark, color: BrandTokens.yellow),
              ]),
              if (area.isNotEmpty) Text(area, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.body()),
              if (row.repName.isNotEmpty)
                Row(children: [
                  const Icon(Icons.person_outline, size: 16, color: BrandTokens.mute),
                  const SizedBox(width: RepTokens.xs),
                  Expanded(child: Text(row.repName, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.body())),
                ]),
            ]),
          ),
          const SizedBox(width: RepTokens.sm),
          RepPill(label: context.statusLabel(row.status), color: RepPill.forStatus(row.status)),
        ]),
        const SizedBox(height: RepTokens.md),
        Container(height: 1, color: BrandTokens.ink3),
        const SizedBox(height: RepTokens.sm),
        Row(children: [
          RepPill(label: lookups.label('store_size', row.sizeCode, ar), color: BrandTokens.ink3, textColor: BrandTokens.white, thinBorder: true),
          const SizedBox(width: RepTokens.sm),
          Expanded(
            child: Text(
              row.lastVisitAt == null ? l.repNeverVisited : l.repLastVisit(context.ago(row.lastVisitAt)),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RepText.body(),
            ),
          ),
        ]),
      ]),
    );
  }
}
