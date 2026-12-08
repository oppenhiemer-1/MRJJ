import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/admin_api.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/charts.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/liquid_progress.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';

/// The six reports of plan 10.7 (server path segment).
enum Report {
  repPerformance('rep-performance'),
  coverage('territory-coverage'),
  classification('classification'),
  durations('visit-durations'),
  stale('stale-stores'),
  targets('targets-progress');

  const Report(this.path);
  final String path;
}

enum RangePreset { last7, last30, last90, thisMonth }

DateTimeRange presetRange(RangePreset p) {
  final n = DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  return switch (p) {
    RangePreset.last7 => DateTimeRange(start: today.subtract(const Duration(days: 6)), end: today),
    RangePreset.last30 => DateTimeRange(start: today.subtract(const Duration(days: 29)), end: today),
    RangePreset.last90 => DateTimeRange(start: today.subtract(const Duration(days: 89)), end: today),
    RangePreset.thisMonth => DateTimeRange(start: DateTime(today.year, today.month), end: today),
  };
}

/// Applied report filters (the chips edit a draft; "apply" commits it, as in the Figma frame).
@immutable
class ReportQuery {
  const ReportQuery({this.report = Report.repPerformance, this.range = RangePreset.last7, this.territoryId, this.repId});

  final Report report;
  final RangePreset range;
  final String? territoryId;
  final String? repId;

  ReportQuery copyWith({Report? report, RangePreset? range, String? Function()? territoryId, String? Function()? repId}) => ReportQuery(
        report: report ?? this.report,
        range: range ?? this.range,
        territoryId: territoryId != null ? territoryId() : this.territoryId,
        repId: repId != null ? repId() : this.repId,
      );

  Map<String, Object?> params() {
    final r = presetRange(range);
    final days = r.end.difference(r.start).inDays + 1;
    return {
      if (report != Report.coverage && report != Report.stale && report != Report.targets) 'from': ymd(r.start),
      if (report != Report.coverage && report != Report.stale) 'to': ymd(r.end),
      if (report == Report.coverage) 'days': days,
      'territory_id': territoryId,
      'rep_id': repId,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ReportQuery && other.report == report && other.range == range && other.territoryId == territoryId && other.repId == repId;

  @override
  int get hashCode => Object.hash(report, range, territoryId, repId);
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportQuery _draft = const ReportQuery();
  ReportQuery _applied = const ReportQuery();
  Json? _data;
  final _rows = <Json>[];
  String? _cursor;
  bool _loading = false;
  Object? _error;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final g = ++_gen;
    setState(() {
      _applied = _draft;
      _data = null;
      _rows.clear();
      _cursor = null;
      _error = null;
    });
    await _page(g, first: true);
  }

  Future<void> _page(int g, {bool first = false}) async {
    if (!first && (_loading || _cursor == null)) return;
    setState(() => _loading = true);
    try {
      final j = await ref.read(adminApiProvider).report(_applied.report.path, {
        ..._applied.params(),
        if (_applied.report == Report.stale) ...{'cursor': _cursor, 'limit': 200},
      });
      if (!mounted || g != _gen) return;
      setState(() {
        _data ??= j;
        _rows.addAll(jsonList(j['items']));
        _cursor = j['next_cursor'] as String?;
      });
    } catch (e) {
      if (mounted && g == _gen) setState(() => _error = e);
    } finally {
      if (mounted && g == _gen) setState(() => _loading = false);
    }
  }

  String _title(BuildContext context, Report r) {
    final l = context.l;
    return switch (r) {
      Report.repPerformance => l.reportRepPerformance,
      Report.coverage => l.reportCoverage,
      Report.classification => l.reportClassification,
      Report.durations => l.reportDurations,
      Report.stale => l.reportStale,
      Report.targets => l.reportTargets,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    final d = _draft;
    final usesRange = d.report != Report.stale && d.report != Report.classification;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navReports, subtitle: l.reportsSubtitle, actions: [
          BrandButton(
            label: l.exportExcel,
            width: 145,
            onPressed: () => saveXlsx(
              context,
              '${_applied.report.path}.xlsx',
              () => ref.read(adminApiProvider).reportXlsx(_applied.report.path, {..._applied.params(), 'lang': ar ? 'ar' : 'en'}),
            ),
          ),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Row(children: [
          Expanded(
            child: FilterDropdownChip<Report>(
              label: l.reportType,
              allLabel: _title(context, Report.repPerformance),
              value: d.report,
              options: [for (final r in Report.values) (r, _title(context, r))],
              onSelected: (v) => setState(() => _draft = d.copyWith(report: v ?? Report.repPerformance)),
            ),
          ),
          const SizedBox(width: BrandTokens.s10),
          Expanded(
            child: usesRange
                ? FilterDropdownChip<RangePreset>(
                    label: l.last7,
                    allLabel: l.last7,
                    value: d.range,
                    options: [
                      (RangePreset.last7, l.last7),
                      (RangePreset.last30, l.last30),
                      (RangePreset.last90, l.last90),
                      (RangePreset.thisMonth, l.thisMonth),
                    ],
                    onSelected: (v) => setState(() => _draft = d.copyWith(range: v ?? RangePreset.last7)),
                  )
                : const SizedBox(),
          ),
          const SizedBox(width: BrandTokens.s10),
          Expanded(
            child: FilterDropdownChip<String>(
              label: l.allTerritories,
              allLabel: l.allTerritories,
              value: d.territoryId,
              options: [for (final t in territories) (t.id, t.name(ar))],
              onSelected: (v) => setState(() => _draft = d.copyWith(territoryId: () => v)),
            ),
          ),
          const SizedBox(width: BrandTokens.s10),
          Expanded(
            child: FilterDropdownChip<String>(
              label: l.allReps,
              allLabel: l.allReps,
              value: d.repId,
              options: [for (final r in reps) (r.id, r.fullName)],
              onSelected: (v) => setState(() => _draft = d.copyWith(repId: () => v)),
            ),
          ),
          const SizedBox(width: BrandTokens.s16),
          BrandButton(label: l.applyFilters, width: 145, onPressed: _draft == _applied && _error == null ? null : _run),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: _error != null
              ? ErrorView(error: _error!, onRetry: _run)
              : _data == null
                  ? const LoadingView()
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SizedBox(height: 270, child: BrandCard(child: _chart(context))),
                      const SizedBox(height: BrandTokens.sectionGap),
                      Expanded(child: _table(context)),
                    ]),
        ),
      ]),
    );
  }

  // ---------------------------------------------------------------- charts

  Widget _chartFrame(BuildContext context, {required String title, Widget? legend, Widget? total, required Widget plot}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeading(title: title, trailing: legend),
          const SizedBox(height: BrandTokens.s16),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: plot),
              if (total != null) ...[const SizedBox(width: BrandTokens.s28), SizedBox(width: 180, child: total)],
            ]),
          ),
        ],
      );

  Widget _total(String value, String caption, [String? note, String? sub]) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(value, style: BrandText.kpiValue().copyWith(fontSize: 42, height: 1.4)),
          Text(caption, style: BrandText.caption(), textAlign: TextAlign.end),
          if (note != null) Text(note, style: BrandText.bodyStrong(BrandTokens.success)),
          if (sub != null) Text(sub, style: BrandText.micro()),
        ],
      );

  Widget _chart(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    switch (_applied.report) {
      case Report.repPerformance:
        final series = jsonList(_data!['series']);
        final visits = series.fold<int>(0, (a, r) => a + r.i('visits'));
        final target = series.fold<int>(0, (a, r) => a + r.i('target'));
        final range = presetRange(_applied.range);
        final long = range.end.difference(range.start).inDays > 14;
        return _chartFrame(
          context,
          title: l.chartVisitsVsTarget,
          legend: Row(mainAxisSize: MainAxisSize.min, children: [
            DotLabel(label: l.legendActual, color: BrandTokens.yellow),
            const SizedBox(width: BrandTokens.s12),
            DotLabel(label: l.legendTarget, color: BrandTokens.dim),
          ]),
          total: _total(
            context.n(visits),
            l.visitsInPeriod,
            target == 0 ? null : l.achievedPct(context.pct(double.parse((visits / target * 100).toStringAsFixed(1)))),
            target == 0 ? null : l.targetTotal(context.n(target)),
          ),
          plot: BarChart(
            values: [for (final r in series) r.i('visits').toDouble()],
            targets: [for (final r in series) r.i('target').toDouble()],
            labels: [for (final r in series) long ? context.dateShort(DateTime.parse(r.s('day'))) : context.weekday(DateTime.parse(r.s('day')))],
          ),
        );
      case Report.coverage:
        final rows = [..._rows]..sort((a, b) => (a.d('pct') ?? 0).compareTo(b.d('pct') ?? 0));
        final stores = rows.fold<int>(0, (a, r) => a + r.i('stores'));
        final visited = rows.fold<int>(0, (a, r) => a + r.i('visited'));
        return _chartFrame(
          context,
          title: l.chartCoverage,
          legend: Text(l.coverageDays(context.n(presetRange(_applied.range).duration.inDays + 1)), style: BrandText.caption()),
          total: _total(l.pctValue(context.pct(stores == 0 ? 0 : double.parse((visited / stores * 100).toStringAsFixed(1)))), l.avgCoverage),
          plot: ListView(children: [
            for (final r in rows)
              BarRow(label: r.s('territory_name'), value: r.d('pct') ?? 0, max: 100, valueText: l.pctValue(context.pct(r.d('pct') ?? 0))),
          ]),
        );
      case Report.classification:
        final bySize = <String, int>{}, byCat = <String, int>{};
        for (final r in _rows) {
          bySize[r.s('size_code')] = (bySize[r.s('size_code')] ?? 0) + r.i('stores');
          byCat[r.s('category_code')] = (byCat[r.s('category_code')] ?? 0) + r.i('stores');
        }
        final total = bySize.values.fold<int>(0, (a, b) => a + b);
        final maxV = [...bySize.values, ...byCat.values].fold<int>(0, (a, b) => a > b ? a : b).toDouble();
        return _chartFrame(
          context,
          title: l.chartClassification,
          total: _total(context.n(total), l.storesInScope),
          plot: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(children: [
                for (final s in lookups.ofKind('store_size'))
                  BarRow(label: s.label(ar), value: (bySize[s.code] ?? 0).toDouble(), max: maxV, valueText: context.n(bySize[s.code] ?? 0), labelWidth: 90),
              ]),
            ),
            const SizedBox(width: BrandTokens.s28),
            Expanded(
              child: Column(children: [
                for (final c in lookups.ofKind('store_category'))
                  BarRow(
                    label: c.label(ar),
                    value: (byCat[c.code] ?? 0).toDouble(),
                    max: maxV,
                    valueText: context.n(byCat[c.code] ?? 0),
                    color: BrandTokens.orange,
                    labelWidth: 90,
                  ),
              ]),
            ),
          ]),
        );
      case Report.durations:
        int sum(String k) => _rows.fold<int>(0, (a, r) => a + r.i(k));
        final buckets = [
          (l.colUnder5, sum('under_5')),
          (l.col5to15, sum('m5_15')),
          (l.col15to30, sum('m15_30')),
          (l.col30to60, sum('m30_60')),
          (l.colOver60, sum('over_60')),
        ];
        final visits = sum('visits');
        final avg = visits == 0 ? 0.0 : _rows.fold<double>(0, (a, r) => a + (r.d('avg_min') ?? 0) * r.i('visits')) / visits;
        return _chartFrame(
          context,
          title: l.chartDurations,
          total: _total(context.n(avg, decimals: 1), l.medianVisit, null, l.nVisits(context.n(visits))),
          plot: BarChart(values: [for (final b in buckets) b.$2.toDouble()], labels: [for (final b in buckets) b.$1]),
        );
      case Report.stale:
        final top = _rows.take(8).toList();
        final maxDays = top.fold<int>(0, (a, r) => r.i('days_since') > a ? r.i('days_since') : a).toDouble();
        return _chartFrame(
          context,
          title: l.chartStale,
          total: _total(context.n(_rows.length), l.staleCount, null, _cursor == null ? null : l.loadMore),
          plot: ListView(children: [
            for (final r in top)
              BarRow(
                label: r.s('name'),
                value: r['days_since'] == null ? maxDays : r.i('days_since').toDouble(),
                max: maxDays == 0 ? 1 : maxDays,
                valueText: r['days_since'] == null ? l.neverVisited : context.n(r.i('days_since')),
                color: BrandTokens.orange,
                labelWidth: 200,
              ),
          ]),
        );
      case Report.targets:
        final items = _rows.map(TargetProgress.fromJson).toList();
        final avg = items.isEmpty ? 0.0 : items.fold<double>(0, (a, t) => a + t.pct) / items.length;
        return _chartFrame(
          context,
          title: l.chartTargets,
          total: _total(l.pctValue(context.pct(double.parse(avg.toStringAsFixed(1)))), l.avgAchievement),
          plot: ListView(children: [
            for (final t in items.take(20))
              SizedBox(
                height: 30,
                child: Row(children: [
                  SizedBox(width: 200, child: Text('${t.userName} · ${context.metricLabel(t.metric)}', style: BrandText.cell(), overflow: TextOverflow.ellipsis)),
                  Expanded(child: LiquidProgress(value: t.pct / 100)),
                  SizedBox(width: 64, child: Text(l.pctValue(context.pct(t.pct)), textAlign: TextAlign.end, style: BrandText.cellStrong(BrandTokens.yellow))),
                ]),
              ),
          ]),
        );
    }
  }

  // ---------------------------------------------------------------- tables

  Widget _table(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    String num1(double? v) => v == null ? l.none : context.n(v, decimals: 1);
    BrandColumn<Json> c(String label, Widget Function(Json) cell, {int flex = 2, double? width}) =>
        BrandColumn<Json>(label: label, cell: cell, flex: flex, width: width);
    Widget t(String s, {Color color = BrandTokens.white, bool strong = false}) => cellText(s, color: color, strong: strong);

    final (List<BrandColumn<Json>> cols, Widget? footer) = switch (_applied.report) {
      Report.repPerformance => (
          [
            c(l.colRep, (r) => t(r.s('rep_name'), strong: true), flex: 3),
            c(l.colTerritory, (r) => t(r.s('territory_name'), color: BrandTokens.mute)),
            c(l.colStoresAdded, (r) => t(context.n(r.i('stores_added')))),
            c(l.colVisits, (r) => t(context.n(r.i('visits')))),
            c(l.colAvgVisit, (r) => t(num1(r.d('avg_visit_min')))),
            c(l.colAvgCoop, (r) => t(num1(r.d('avg_coop')))),
            c(l.colShiftHours, (r) => t(num1(r.d('shift_hours')))),
            c(l.colDistance, (r) => t(num1(r.d('distance_km')))),
            c(l.colTasksDone, (r) => t(context.n(r.i('tasks_done')))),
            c(l.colTargetPct, (r) => t(r.d('target_pct') == null ? l.none : l.pctValue(context.pct(r.d('target_pct')!)), color: BrandTokens.success)),
          ],
          Text(
            l.totalsLine(
              context.n(_rows.fold<int>(0, (a, r) => a + r.i('stores_added'))),
              context.n(_rows.fold<int>(0, (a, r) => a + r.i('visits'))),
              context.n(_rows.fold<int>(0, (a, r) => a + r.i('tasks_done'))),
            ),
            style: BrandText.captionStrong(BrandTokens.yellow),
          ),
        ),
      Report.coverage => (
          [
            c(l.colTerritory, (r) => t(r.s('territory_name'), strong: true), flex: 3),
            c(l.colGovernorate, (r) => t(r.s('governorate'), color: BrandTokens.mute)),
            c(l.colStores, (r) => t(context.n(r.i('stores')))),
            c(l.colVisited, (r) => t(context.n(r.i('visited')))),
            c(l.colCoverage, (r) => t(l.pctValue(context.pct(r.d('pct') ?? 0)), color: BrandTokens.success)),
          ],
          null,
        ),
      Report.classification => (
          [
            c(l.colSize, (r) => t(lookups.label('store_size', r.s('size_code'), ar), strong: true)),
            c(l.colCategory, (r) => t(lookups.label('store_category', r.s('category_code'), ar))),
            c(l.colStores, (r) => t(context.n(r.i('stores')))),
            c(l.colBenchmark, (r) => t(context.n(r.i('benchmark')))),
            c(l.colWarehouse, (r) => t(context.n(r.i('with_warehouse')))),
          ],
          null,
        ),
      Report.durations => (
          [
            c(l.colRep, (r) => t(r.s('rep_name'), strong: true), flex: 3),
            c(l.colVisits, (r) => t(context.n(r.i('visits')))),
            c(l.colAverage, (r) => t(num1(r.d('avg_min')))),
            c(l.colMedian, (r) => t(num1(r.d('median_min')))),
            c(l.colUnder5, (r) => t(context.n(r.i('under_5')), color: r.i('under_5') > 0 ? BrandTokens.orange : BrandTokens.white)),
            c(l.col5to15, (r) => t(context.n(r.i('m5_15')))),
            c(l.col15to30, (r) => t(context.n(r.i('m15_30')))),
            c(l.col30to60, (r) => t(context.n(r.i('m30_60')))),
            c(l.colOver60, (r) => t(context.n(r.i('over_60')))),
            c(l.colAutoClosed, (r) => t(context.n(r.i('auto_closed')), color: r.i('auto_closed') > 0 ? BrandTokens.danger : BrandTokens.white)),
          ],
          null,
        ),
      Report.stale => (
          [
            c(l.colStoreName, (r) => t(r.s('name'), strong: true), flex: 3),
            c(l.colTerritory, (r) => t(r.s('territory_name'))),
            c(l.colRep, (r) => t(r.s('rep_name'))),
            c(l.colSize, (r) => t(lookups.label('store_size', r.s('size_code'), ar))),
            c(l.colLastVisit, (r) => t(r.dt('last_visit_at') == null ? l.neverVisited : context.date(r.dt('last_visit_at')!), color: BrandTokens.mute)),
            c(l.colDaysSince, (r) => t(r['days_since'] == null ? l.none : context.n(r.i('days_since')), color: BrandTokens.orange)),
          ],
          null,
        ),
      Report.targets => (
          [
            c(l.colRep, (r) => t(r.s('user_name'), strong: true), flex: 3),
            c(l.colMetric, (r) => t(context.metricLabel(r.s('metric')))),
            c(l.colPeriod, (r) => t(context.periodLabel(r.s('period')))),
            c(l.colTarget, (r) => t(context.n(r.i('target_value')))),
            c(l.colAchieved, (r) => t(context.n(r.i('achieved')), color: BrandTokens.yellow)),
            c(l.colProgress, (r) => t(l.pctValue(context.pct(r.d('pct') ?? 0)), color: (r.d('pct') ?? 0) >= 100 ? BrandTokens.success : BrandTokens.white)),
          ],
          null,
        ),
    };
    final range = presetRange(_applied.range);
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(
          title: _applied.report == Report.repPerformance ? l.teamSummary : l.reportTable,
          trailing: Text(l.dateRange(context.dateShort(range.start), context.date(range.end)), style: BrandText.caption()),
        ),
        const SizedBox(height: BrandTokens.s8),
        Expanded(
          child: BrandTable<Json>(
            rows: _rows,
            rowKey: (r) => '${r['id'] ?? r['rep_id'] ?? r['territory_id'] ?? '${r['size_code']}-${r['category_code']}'}',
            rowHeight: 40,
            headerHeight: 38,
            hasMore: _cursor != null,
            loadingMore: _loading,
            onLoadMore: () => _page(_gen),
            empty: EmptyView(text: l.noResults),
            columns: cols,
          ),
        ),
        if (footer != null) Padding(padding: const EdgeInsets.only(top: BrandTokens.s10), child: footer),
      ]),
    );
  }
}
