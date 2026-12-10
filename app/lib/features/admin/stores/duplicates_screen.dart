import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/router.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import '../shell/admin_shell.dart';
import 'store_detail_panel.dart';

/// Duplicates review (plan 10.2; no Figma frame — built from the Stores frame components):
/// pair list on the start side, side-by-side compare with per-field choice, merge into the survivor.
class DuplicatesScreen extends ConsumerStatefulWidget {
  const DuplicatesScreen({super.key});

  @override
  ConsumerState<DuplicatesScreen> createState() => _DuplicatesScreenState();
}

class _DuplicatesScreenState extends ConsumerState<DuplicatesScreen> {
  final _pairs = <DuplicatePair>[];
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  Object? _error;
  DuplicatePair? _selected;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _pairs.clear();
        _cursor = null;
        _done = false;
      }
    });
    try {
      final p = await ref.read(adminApiProvider).duplicates(cursor: _cursor);
      if (!mounted) return;
      setState(() {
        _pairs.addAll(p.items);
        _cursor = p.nextCursor;
        _done = p.nextCursor == null;
        _selected ??= _pairs.isEmpty ? null : _pairs.first;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final radius = (ref.watch(settingsProvider).value?['duplicate_radius_m'] ?? 30).toInt();
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.dupTitle, subtitle: l.dupSubtitle(context.n(radius)), actions: [
          BrandButton.secondary(label: l.backToStores, onPressed: () => context.go(Routes.stores)),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 340,
              child: BrandCard(
                padding: const EdgeInsets.symmetric(vertical: BrandTokens.s8),
                child: _error != null && _pairs.isEmpty
                    ? ErrorView(error: _error!, onRetry: () => _load(reset: true))
                    : _pairs.isEmpty && _loading
                        ? const LoadingView()
                        : _pairs.isEmpty
                            ? EmptyView(text: l.noDuplicates, icon: Icons.verified_outlined)
                            : NotificationListener<ScrollNotification>(
                                onNotification: (n) {
                                  if (!_done && n.metrics.extentAfter < 300) _load();
                                  return false;
                                },
                                child: ListView.builder(
                                  itemCount: _pairs.length + (_done ? 0 : 1),
                                  itemBuilder: (context, i) {
                                    if (i >= _pairs.length) return const SizedBox(height: 48, child: LoadingView());
                                    final p = _pairs[i];
                                    final sel = identical(p, _selected);
                                    return Material(
                                      color: sel ? BrandTokens.ink3 : Colors.transparent,
                                      child: InkWell(
                                        onTap: () => setState(() => _selected = p),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16, vertical: BrandTokens.s10),
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                            Text(p.aName, style: BrandText.cellStrong(), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            Text(p.bName, style: BrandText.cell(BrandTokens.mute), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: BrandTokens.s4),
                                            Row(children: [
                                              DotLabel(
                                                label: p.reason == 'phone' ? l.dupReasonPhone : l.dupReasonProximity,
                                                color: p.reason == 'phone' ? BrandTokens.orange : BrandTokens.yellow,
                                              ),
                                              const Spacer(),
                                              Text(l.dupMeta(context.n(p.distanceM.round()), context.n((p.similarity * 100).round())), style: BrandText.micro()),
                                            ]),
                                          ]),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
              ),
            ),
            const SizedBox(width: BrandTokens.cardGap),
            Expanded(
              child: _selected == null
                  ? BrandCard(child: EmptyView(text: l.noDuplicates))
                  : _Compare(
                      key: ValueKey('${_selected!.aId}-${_selected!.bId}'),
                      pair: _selected!,
                      onMerged: () {
                        ref.invalidate(pendingCountProvider);
                        setState(() => _selected = null);
                        _load(reset: true);
                      },
                    ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// A field that can be chosen from either store during a merge.
class _Field {
  const _Field(this.key, this.label, this.display, this.value);
  final String key;
  final String label;
  final String Function(StoreDetail) display;
  final Object? Function(StoreDetail) value;
}

class _Compare extends ConsumerStatefulWidget {
  const _Compare({super.key, required this.pair, required this.onMerged});

  final DuplicatePair pair;
  final VoidCallback onMerged;

  @override
  ConsumerState<_Compare> createState() => _CompareState();
}

class _CompareState extends ConsumerState<_Compare> {
  /// true = store A survives.
  bool _keepA = true;

  /// Field key -> take the value from A (true) or B (false).
  final _fromA = <String, bool>{};
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final a = ref.watch(storeDetailProvider(widget.pair.aId));
    final b = ref.watch(storeDetailProvider(widget.pair.bId));
    if (a.hasError || b.hasError) {
      return BrandCard(
        child: ErrorView(
          error: (a.error ?? b.error)!,
          onRetry: () {
            ref.invalidate(storeDetailProvider(widget.pair.aId));
            ref.invalidate(storeDetailProvider(widget.pair.bId));
          },
        ),
      );
    }
    if (!a.hasValue || !b.hasValue) return const BrandCard(child: LoadingView());
    final da = a.value!, db = b.value!;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final fields = <_Field>[
      _Field('name', l.fieldName, (d) => d.row.name, (d) => d.row.name),
      _Field('address', l.fieldAddress, (d) => d.row.address ?? l.none, (d) => d.row.address),
      _Field('size_code', l.fieldSize, (d) => lookups.label('store_size', d.row.sizeCode, ar), (d) => d.row.sizeCode),
      _Field('category_code', l.fieldCategory, (d) => lookups.label('store_category', d.row.categoryCode, ar), (d) => d.row.categoryCode),
      _Field('territory_id', l.fieldTerritory, (d) => d.row.territory(ar), (d) => d.row.territoryId),
      _Field('owner_rep_id', l.fieldRep, (d) => d.row.repName, (d) => d.row.repId),
      _Field('business_rating', l.fieldRating, (d) => d.row.rating == null ? l.none : context.n(d.row.rating!), (d) => d.row.rating),
      _Field('is_benchmark', l.fieldBenchmark, (d) => d.row.isBenchmark ? l.yes : l.no, (d) => d.row.isBenchmark),
      _Field('has_warehouse', l.fieldWarehouse, (d) => d.row.hasWarehouse ? l.yes : l.no, (d) => d.row.hasWarehouse),
      _Field('location', '${l.fieldLat} / ${l.fieldLng}', (d) => '${d.row.lat.toStringAsFixed(5)}, ${d.row.lng.toStringAsFixed(5)}',
          (d) => {'lat': d.row.lat, 'lng': d.row.lng}),
      _Field('notes', l.fieldNotes, (d) => d.notes ?? l.none, (d) => d.notes),
    ];
    bool takeA(String k) => _fromA[k] ?? _keepA;

    Future<void> merge() async {
      final survivor = _keepA ? da : db;
      final source = _keepA ? db : da;
      final body = <String, Object?>{};
      for (final f in fields) {
        final chosen = takeA(f.key) ? da : db;
        // Only send values that differ from what the survivor already has.
        if (!identical(chosen, survivor) && f.display(chosen) != f.display(survivor)) body[f.key] = f.value(chosen);
      }
      final ok = await confirmDialog(context, l.mergeHint, action: l.mergeStores);
      if (!ok || !mounted) return;
      setState(() => _busy = true);
      try {
        await ref.read(adminApiProvider).merge(source.row.id, survivor.row.id, body);
        if (mounted) toast(this.context, l.merged);
        widget.onMerged();
      } catch (e) {
        if (mounted) toast(this.context, this.context.errorText(e), error: true);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    Widget header(StoreDetail d, String title, bool isA) => Expanded(
          child: InkWell(
            onTap: () => setState(() {
              _keepA = isA;
              _fromA.clear();
            }),
            borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
            child: Container(
              padding: const EdgeInsets.all(BrandTokens.s12),
              decoration: BoxDecoration(
                color: BrandTokens.ink3,
                borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
                border: Border.all(color: _keepA == isA ? BrandTokens.yellow : BrandTokens.ink3, width: 1.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(title, style: BrandText.captionStrong()),
                  const Spacer(),
                  if (_keepA == isA) Text(l.keepStore, style: BrandText.captionStrong(BrandTokens.yellow)),
                ]),
                Text(d.row.name, style: BrandText.cardTitle(), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: BrandTokens.s4),
                Row(children: [
                  StatusPill(label: context.statusLabel(d.row.status), color: StatusPill.colorFor(d.row.status), width: 96),
                  const SizedBox(width: BrandTokens.s8),
                  Flexible(
                    child: Text(
                      '${l.contacts}: ${context.n(d.contacts.length)} • ${l.visitHistory}: ${context.n(d.visits.length)} • ${l.photos}: ${context.n(d.photos.length)}',
                      style: BrandText.micro(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        );

    Widget choice(StoreDetail d, _Field f, bool isA) {
      final on = takeA(f.key) == isA;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _fromA[f.key] = isA),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s10),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: on ? BrandTokens.yellow.withValues(alpha: 0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(BrandTokens.radiusField),
            ),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 16, color: on ? BrandTokens.yellow : BrandTokens.mute),
              const SizedBox(width: BrandTokens.s8),
              Expanded(child: Text(f.display(d), style: BrandText.cell(on ? BrandTokens.white : BrandTokens.mute), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          ),
        ),
      );
    }

    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(title: l.compare),
        const SizedBox(height: BrandTokens.s12),
        Row(children: [
          const SizedBox(width: 150),
          header(da, l.storeA, true),
          const SizedBox(width: BrandTokens.s12),
          header(db, l.storeB, false),
        ]),
        const SizedBox(height: BrandTokens.s12),
        Expanded(
          child: ListView(children: [
            for (final f in fields)
              Container(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.ink3))),
                child: Row(children: [
                  SizedBox(width: 150, child: Text(f.label, style: BrandText.cellStrong(BrandTokens.mute))),
                  choice(da, f, true),
                  const SizedBox(width: BrandTokens.s12),
                  choice(db, f, false),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: BrandTokens.s12),
        Row(children: [
          Expanded(child: Text(l.mergeHint, style: BrandText.caption())),
          const SizedBox(width: BrandTokens.s16),
          BrandButton(label: l.mergeStores, icon: Icons.merge_type, onPressed: merge, busy: _busy),
        ]),
      ]),
    );
  }
}
