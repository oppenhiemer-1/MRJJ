import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/router.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/admin_api.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import '../shell/admin_shell.dart';
import 'store_detail_panel.dart';

/// Figma Stores frame: heading with export, filter row, registry table (checkbox column,
/// bulk approve) and the 328-wide detail panel. Paging is keyset, loaded as the list scrolls.
class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key, this.initialStatus, this.initialQuery});

  final String? initialStatus;
  final String? initialQuery;

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  static const _pageSize = 200;

  late StoreFilter _filter = _initialFilter();
  String _sort = 'created_at';
  bool _asc = false;
  final _rows = <StoreRow>[];
  String? _cursor;
  bool _loading = false;
  Object? _error;
  int _gen = 0;
  ({int total, int pending})? _count;
  String? _selected;
  final _checked = <String>{};
  bool _bulkBusy = false;
  Timer? _debounce;

  StoreFilter _initialFilter() => StoreFilter(
        q: widget.initialQuery ?? '',
        status: const {'pending', 'approved', 'rejected'}.contains(widget.initialStatus) ? widget.initialStatus : null,
      );

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(StoresScreen old) {
    super.didUpdateWidget(old);
    // The top-bar search and the bell navigate here with new query parameters.
    if (old.initialQuery != widget.initialQuery || old.initialStatus != widget.initialStatus) {
      _filter = _initialFilter();
      _reload();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final gen = ++_gen;
    setState(() {
      _rows.clear();
      _cursor = null;
      _error = null;
      _checked.clear();
    });
    unawaited(ref.read(adminApiProvider).storeCount(_filter).then((c) {
      if (mounted && gen == _gen) setState(() => _count = c);
    }, onError: (_) {}));
    await _loadMore(gen: gen, first: true);
  }

  Future<void> _loadMore({int? gen, bool first = false}) async {
    final g = gen ?? _gen;
    if (_loading && !first) return;
    if (!first && _cursor == null) return;
    setState(() => _loading = true);
    try {
      final page = await ref.read(adminApiProvider).stores(_filter, sort: _sort, asc: _asc, cursor: _cursor, limit: _pageSize);
      if (!mounted || g != _gen) return;
      setState(() {
        _rows.addAll(page.items);
        _cursor = page.nextCursor;
      });
    } catch (e) {
      if (mounted && g == _gen) setState(() => _error = e);
    } finally {
      if (mounted && g == _gen) setState(() => _loading = false);
    }
  }

  void _setFilter(StoreFilter f) {
    if (f == _filter) return;
    _filter = f;
    _reload();
  }

  void _onSort(String key) {
    if (_sort == key) {
      _asc = !_asc;
    } else {
      _sort = key;
      _asc = key == 'name' || key == 'territory' || key == 'rep';
    }
    _reload();
  }

  void _afterChange() {
    ref.invalidate(pendingCountProvider);
    _reload();
  }

  Future<void> _bulkApprove() async {
    setState(() => _bulkBusy = true);
    try {
      await ref.read(adminApiProvider).bulkApprove(_checked.toList());
      if (mounted) toast(context, context.l.saved);
      _afterChange();
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    final staleDays = (ref.watch(settingsProvider).value?['stale_store_days'] ?? 30).toInt();
    final f = _filter;

    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(
          title: l.navStores,
          subtitle: _count == null ? null : l.storesSubtitle(context.n(_count!.total), context.n(_count!.pending)),
          actions: [
            BrandButton.secondary(label: l.duplicates, icon: Icons.content_copy_outlined, onPressed: () => context.go(Routes.duplicates)),
            BrandButton.secondary(
              label: l.export,
              onPressed: () => saveXlsx(context, 'stores.xlsx', () => ref.read(adminApiProvider).exportStores(_filter, ar ? 'ar' : 'en')),
            ),
          ],
        ),
        const SizedBox(height: BrandTokens.sectionGap),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 300,
            child: SearchInput(
              hint: l.storeSearchHint,
              initial: f.q,
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), () => _setFilter(_filter.copyWith(q: v.trim())));
              },
            ),
          ),
          const SizedBox(width: BrandTokens.s12),
          Expanded(
            child: Wrap(spacing: BrandTokens.s10, runSpacing: BrandTokens.s8, children: [
              FilterDropdownChip<String>(
                label: l.allTerritories,
                allLabel: l.allTerritories,
                value: f.territoryId,
                options: [for (final t in territories) (t.id, t.name(ar))],
                onSelected: (v) => _setFilter(f.copyWith(territoryId: () => v)),
              ),
              FilterDropdownChip<String>(
                label: l.allStatuses,
                allLabel: l.allStatuses,
                value: f.status,
                options: [for (final s in const ['pending', 'approved', 'rejected']) (s, context.statusLabel(s))],
                onSelected: (v) => _setFilter(f.copyWith(status: () => v)),
              ),
              FilterDropdownChip<String>(
                label: l.allCategories,
                allLabel: l.allCategories,
                value: f.categoryCode,
                options: [for (final o in lookups.ofKind('store_category')) (o.code, o.label(ar))],
                onSelected: (v) => _setFilter(f.copyWith(categoryCode: () => v)),
              ),
              FilterDropdownChip<String>(
                label: l.allSizes,
                allLabel: l.allSizes,
                value: f.sizeCode,
                options: [for (final o in lookups.ofKind('store_size')) (o.code, o.label(ar))],
                onSelected: (v) => _setFilter(f.copyWith(sizeCode: () => v)),
              ),
              FilterDropdownChip<String>(
                label: l.allReps,
                allLabel: l.allReps,
                value: f.repId,
                options: [for (final u in reps) (u.id, u.fullName)],
                onSelected: (v) => _setFilter(f.copyWith(repId: () => v)),
              ),
              FilterDropdownChip<bool>(
                label: l.anyStore,
                allLabel: l.anyStore,
                value: f.benchmark,
                options: [(true, l.benchmarkOnly), (false, l.nonBenchmark)],
                onSelected: (v) => _setFilter(f.copyWith(benchmark: () => v)),
              ),
              FilterDropdownChip<int>(
                label: l.anyVisit,
                allLabel: l.anyVisit,
                value: f.staleDays,
                options: [for (final d in {7, staleDays, 60, 90}) (d, l.staleFilter(context.n(d)))],
                onSelected: (v) => _setFilter(f.copyWith(staleDays: () => v)),
              ),
            ]),
          ),
          const SizedBox(width: BrandTokens.s12),
          BrandButton.secondary(label: l.reset, onPressed: f.isEmpty ? null : () => _setFilter(const StoreFilter())),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: _registry(context, lookups, ar)),
            if (_selected != null) ...[
              const SizedBox(width: BrandTokens.cardGap),
              SizedBox(
                width: 328,
                child: StoreDetailPanel(
                  key: ValueKey(_selected),
                  storeId: _selected!,
                  onClose: () => setState(() => _selected = null),
                  onChanged: _afterChange,
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _registry(BuildContext context, List<LookupOption> lookups, bool ar) {
    final l = context.l;
    final pendingRows = _rows.where((r) => r.status == 'pending').map((r) => r.id).toSet();
    final allChecked = pendingRows.isNotEmpty && _checked.containsAll(pendingRows);
    return BrandCard(
      padding: const EdgeInsets.fromLTRB(BrandTokens.s12, BrandTokens.s20, BrandTokens.s12, BrandTokens.s12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: BrandTokens.controlHeight,
          child: Row(children: [
            if (_checked.isNotEmpty) ...[
              DotLabel(label: l.selectedCount(context.n(_checked.length)), color: BrandTokens.yellow, style: BrandText.cellStrong(BrandTokens.yellow)),
              const SizedBox(width: BrandTokens.s12),
              TextButton(onPressed: () => setState(_checked.clear), child: Text(l.clearSelection, style: BrandText.caption())),
            ] else
              Text(l.showingOf(context.n(_rows.length), context.n(_count?.total ?? _rows.length)), style: BrandText.caption()),
            const Spacer(),
            BrandButton(
              label: l.approveSelected(context.n(_checked.length)),
              onPressed: _checked.isEmpty ? null : _bulkApprove,
              busy: _bulkBusy,
            ),
          ]),
        ),
        const SizedBox(height: BrandTokens.s12),
        Expanded(
          child: _error != null && _rows.isEmpty
              ? ErrorView(error: _error!, onRetry: _reload)
              : BrandTable<StoreRow>(
                  rows: _rows,
                  rowKey: (r) => r.id,
                  selectedKey: _selected,
                  onRowTap: (r) => setState(() => _selected = r.id),
                  hasMore: _cursor != null,
                  loadingMore: _loading,
                  onLoadMore: _loadMore,
                  sortKey: _sort,
                  sortAsc: _asc,
                  onSort: _onSort,
                  empty: EmptyView(text: l.noResults),
                  leading: (
                    width: 36,
                    header: Checkbox(
                      value: allChecked,
                      onChanged: pendingRows.isEmpty
                          ? null
                          : (v) => setState(() => v == true ? _checked.addAll(pendingRows) : _checked.removeAll(pendingRows)),
                    ),
                    cell: (r) => r.status != 'pending'
                        ? const SizedBox.shrink()
                        : Checkbox(
                            value: _checked.contains(r.id),
                            onChanged: (v) => setState(() => v == true ? _checked.add(r.id) : _checked.remove(r.id)),
                          ),
                  ),
                  columns: [
                    BrandColumn(
                      label: l.colStoreName,
                      flex: 3,
                      sortKey: 'name',
                      cell: (r) => Row(children: [
                        Flexible(child: cellText(r.name, strong: true)),
                        if (r.isBenchmark) ...[
                          const SizedBox(width: BrandTokens.s6),
                          const Icon(Icons.star_rounded, size: 14, color: BrandTokens.orange),
                        ],
                      ]),
                    ),
                    BrandColumn(label: l.colSize, flex: 2, sortKey: 'size_code', cell: (r) => cellText(lookups.label('store_size', r.sizeCode, ar))),
                    BrandColumn(
                      label: l.colCategory,
                      flex: 2,
                      sortKey: 'category_code',
                      cell: (r) => cellText(lookups.label('store_category', r.categoryCode, ar)),
                    ),
                    BrandColumn(label: l.colTerritory, flex: 2, sortKey: 'territory', cell: (r) => cellText(r.territory(ar))),
                    BrandColumn(label: l.colRep, flex: 2, sortKey: 'rep', cell: (r) => cellText(r.repName)),
                    BrandColumn(
                      label: l.colLastVisit,
                      flex: 2,
                      cell: (r) => cellText(r.lastVisitAt == null ? l.neverVisited : context.ago(r.lastVisitAt), color: BrandTokens.mute),
                    ),
                    BrandColumn(
                      label: l.colStatus,
                      width: 120,
                      sortKey: 'status',
                      cell: (r) => StatusPill(label: context.statusLabel(r.status), color: StatusPill.colorFor(r.status)),
                    ),
                  ],
                ),
        ),
      ]),
    );
  }
}
