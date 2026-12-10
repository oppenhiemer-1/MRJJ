import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import 'rep_providers.dart';
import 'widgets/rep_ui.dart';

/// Stitch screen 3: title with map toggle and "+", search, status chips, store cards.
/// A second chip row adds the plan's size, category and last-visit filters (section 10.3).
class RepStoresScreen extends ConsumerStatefulWidget {
  const RepStoresScreen({super.key});

  @override
  ConsumerState<RepStoresScreen> createState() => _RepStoresScreenState();
}

class _RepStoresScreenState extends ConsumerState<RepStoresScreen> {
  late final _search = TextEditingController(text: ref.read(storeQueryProvider).text);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pick<T>(String title, T? selected, List<(T?, String)> options, void Function(T?) set) async {
    final picked = await showRepPicker<T>(context, title: title, selected: selected, options: options);
    if (picked != null) set(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final f = ref.watch(storeQueryProvider);
    final q = ref.read(storeQueryProvider.notifier);
    final rows = ref.watch(storeListProvider);
    final total = ref.watch(storeCountProvider).value ?? 0;
    final lookups = ref.watch(localLookupsProvider).value ?? const [];
    final days = (ref.watch(thresholdsProvider).value ?? Thresholds.defaults).staleStoreDays;

    String visitLabel(VisitFilter v) => switch (v) {
          VisitFilter.any => l.anyVisit,
          VisitFilter.recent => l.repVisitedWithin(context.n(days)),
          VisitFilter.stale => l.staleFilter(context.n(days)),
          VisitFilter.never => l.repNeverVisited,
        };
    List<(String?, String)> options(String kind, String all) => [(null, all), for (final o in lookups.ofKind(kind)) (o.code, ar ? o.labelAr : o.labelEn)];
    Widget chip(String label, bool selected, VoidCallback onTap) => RepChip(label: label, selected: selected, onTap: onTap);
    Widget picker(String label, bool selected, VoidCallback onTap) =>
        RepChip(label: label, selected: selected, onTap: onTap, icon: Icons.keyboard_arrow_down);

    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
        sliver: SliverList.list(children: [
          Row(children: [
            Expanded(child: Text(l.repStoresTitle, style: RepText.headlineLg())),
            GestureDetector(
              onTap: () => context.push('/stores/map'),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: RepTokens.md),
                decoration: repBox(radius: RepTokens.radiusControl),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.map_outlined, size: 20, color: BrandTokens.white),
                  const SizedBox(width: RepTokens.xs),
                  Text(l.repMap, style: RepText.label()),
                ]),
              ),
            ),
            const SizedBox(width: RepTokens.sm),
            RepIconButton(icon: Icons.add, primary: true, tooltip: l.repAddStore, onPressed: () => context.push('/stores/new')),
          ]),
          const SizedBox(height: RepTokens.lg),
          TextField(
            controller: _search,
            onChanged: ref.read(storeQueryProvider.notifier).setText,
            // Drop focus on any tap elsewhere (e.g. a store row), or it comes back with the
            // keyboard when the rep returns from that store and hides the bottom tabs.
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            textInputAction: TextInputAction.search,
            style: RepText.bodyLg(),
            cursorColor: BrandTokens.yellow,
            decoration: InputDecoration(
              hintText: l.repSearchStores,
              hintStyle: RepText.bodyLg(BrandTokens.dim),
              prefixIcon: const Icon(Icons.search, color: BrandTokens.mute),
              filled: true,
              fillColor: BrandTokens.ink3,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(RepTokens.radiusControl), borderSide: const BorderSide(color: BrandTokens.line, width: 2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(RepTokens.radiusControl), borderSide: const BorderSide(color: BrandTokens.yellow, width: 2)),
            ),
          ),
          const SizedBox(height: RepTokens.lg),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              // "All" drops every filter; the others toggle and combine.
              chip(l.repAllCount(context.n(total)), !f.narrowed, q.clearFilters),
              const SizedBox(width: RepTokens.sm),
              chip(l.statusApproved, f.status == 'approved', () => q.toggleStatus('approved')),
              const SizedBox(width: RepTokens.sm),
              chip(l.statusPending, f.status == 'pending', () => q.toggleStatus('pending')),
              const SizedBox(width: RepTokens.sm),
              chip(l.statusRejected, f.status == 'rejected', () => q.toggleStatus('rejected')),
              const SizedBox(width: RepTokens.sm),
              chip(l.repBenchmark, f.benchmark, q.toggleBenchmark),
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
              const SizedBox(width: RepTokens.sm),
              picker(
                f.categoryCode == null ? l.allCategories : lookups.label('store_category', f.categoryCode!, ar),
                f.categoryCode != null,
                () => _pick(l.repCategory, f.categoryCode, options('store_category', l.allCategories), q.setCategory),
              ),
              const SizedBox(width: RepTokens.sm),
              picker(
                visitLabel(f.visit),
                f.visit != VisitFilter.any,
                () => _pick<VisitFilter>(l.colLastVisit, f.visit, [for (final v in VisitFilter.values) (v, visitLabel(v))], (v) => q.setVisit(v ?? VisitFilter.any)),
              ),
            ]),
          ),
          const SizedBox(height: RepTokens.lg),
        ]),
      ),
      rows.when(
        loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: BrandTokens.yellow))),
        error: (e, _) => SliverToBoxAdapter(child: RepEmpty(text: '$e')),
        data: (list) => list.isEmpty
            ? SliverToBoxAdapter(
                child: RepEmpty(
                  text: f.narrowed || f.text.trim().isNotEmpty ? l.repNoMatchingStores : l.repNoStores,
                  icon: Icons.storefront_outlined,
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(RepTokens.margin, 0, RepTokens.margin, RepTokens.xl),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: RepTokens.md),
                  itemBuilder: (context, i) => _StoreCard(row: list[i], lookups: lookups),
                ),
              ),
      ),
    ]);
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.row, required this.lookups});

  final StoreRow row;
  final List<dynamic> lookups;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = row.store;
    final ls = lookups.cast<dynamic>();
    String label(String kind, String code) {
      for (final o in ls) {
        if (o.kind == kind && o.code == code) return context.isAr ? o.labelAr as String : o.labelEn as String;
      }
      return code;
    }

    return RepCard(
      onTap: () => context.push('/stores/${s.id}'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(s.name, style: RepText.titleLg()),
                if (s.isBenchmark) RepPill(label: l.repBenchmark, color: BrandTokens.yellow),
              ]),
              if ((s.address ?? '').isNotEmpty) Text(s.address!, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.body()),
            ]),
          ),
          const SizedBox(width: RepTokens.sm),
          RepPill(label: context.statusLabel(s.status), color: RepPill.forStatus(s.status)),
        ]),
        const SizedBox(height: RepTokens.md),
        Container(height: 1, color: BrandTokens.ink3),
        const SizedBox(height: RepTokens.sm),
        Row(children: [
          RepPill(label: label('store_size', s.sizeCode), color: BrandTokens.ink3, textColor: BrandTokens.white, thinBorder: true),
          const Spacer(),
          Text(row.lastVisit == null ? l.repNeverVisited : l.repLastVisit(context.ago(row.lastVisit!.toLocal())), style: RepText.body()),
        ]),
      ]),
    );
  }
}
