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
import '../../../widgets/brand_chips.dart';
import '../../../widgets/charts.dart';
import '../../../widgets/kpi_tile.dart';
import '../../../widgets/liquid_progress.dart';
import '../../../widgets/map_pins.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';

enum DashPeriod { today, week, month }

/// Iraq weeks start on Saturday (DECISIONS.md).
DateTimeRange periodRange(DashPeriod p, [DateTime? now]) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  return switch (p) {
    DashPeriod.today => DateTimeRange(start: today, end: today),
    DashPeriod.week => DateTimeRange(start: today.subtract(Duration(days: (today.weekday + 1) % 7)), end: today),
    DashPeriod.month => DateTimeRange(start: DateTime(today.year, today.month), end: today),
  };
}

class _Period extends Notifier<DashPeriod> {
  @override
  DashPeriod build() => DashPeriod.week;
  void set(DashPeriod p) => state = p;
}

final dashPeriodProvider = NotifierProvider<_Period, DashPeriod>(_Period.new);

final dashboardProvider = FutureProvider.autoDispose<Json>((ref) {
  final r = periodRange(ref.watch(dashPeriodProvider));
  return ref.watch(adminApiProvider).dashboard(r.start, r.end);
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final period = ref.watch(dashPeriodProvider);
    final data = ref.watch(dashboardProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navDashboard, subtitle: l.dashSubtitle, actions: [
          ChipToggle<DashPeriod>(
            value: period,
            options: [(DashPeriod.today, l.periodToday), (DashPeriod.week, l.periodWeek), (DashPeriod.month, l.periodMonth)],
            onChanged: ref.read(dashPeriodProvider.notifier).set,
          ),
          BrandButton(label: l.reviewPending, icon: Icons.fact_check_outlined, onPressed: () => context.go('${Routes.stores}?status=pending')),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        switch (data) {
          AsyncData(:final value) => _Body(data: value, period: period),
          AsyncError(:final error) => SizedBox(height: 400, child: ErrorView(error: error, onRetry: () => ref.invalidate(dashboardProvider))),
          _ => const SizedBox(height: 400, child: LoadingView()),
        },
      ]),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.data, required this.period});

  final Json data;
  final DashPeriod period;

  String _delta(BuildContext context, int now, int prev) {
    if (prev == 0 || now == prev) return context.l.kpiFlat;
    final p = ((now - prev) / prev * 100).abs();
    return now > prev ? context.l.kpiUp(context.pct(double.parse(p.toStringAsFixed(1)))) : context.l.kpiDown(context.pct(double.parse(p.toStringAsFixed(1))));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final k = Json.from(data['kpis'] as Map);
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final activeShare = k.i('total_reps') == 0 ? 0 : k.i('active_reps') / k.i('total_reps') * 100;
    final periodLabel = switch (period) { DashPeriod.today => l.periodToday, DashPeriod.week => l.periodWeek, DashPeriod.month => l.periodMonth };

    Widget kpi(String label, String value, String note, Color color, VoidCallback onTap) =>
        Expanded(child: KpiTile(label: label, value: value, note: note, noteColor: color, onTap: onTap));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        kpi(l.kpiNewStores, context.n(k.i('new_stores')), _delta(context, k.i('new_stores'), k.i('prev_new_stores')),
            k.i('new_stores') >= k.i('prev_new_stores') ? BrandTokens.success : BrandTokens.danger, () => context.go(Routes.stores)),
        const SizedBox(width: BrandTokens.cardGap),
        kpi(l.kpiVisits, context.n(k.i('visits')), _delta(context, k.i('visits'), k.i('prev_visits')),
            k.i('visits') >= k.i('prev_visits') ? BrandTokens.success : BrandTokens.danger, () => context.go(Routes.reports)),
        const SizedBox(width: BrandTokens.cardGap),
        kpi(l.kpiActiveReps, '${context.n(k.i('active_reps'))} / ${context.n(k.i('total_reps'))}', l.kpiActiveShare(context.pct(activeShare.round())),
            BrandTokens.success, () => context.go(Routes.map)),
        const SizedBox(width: BrandTokens.cardGap),
        kpi(l.kpiPending, context.n(k.i('pending')), l.kpiNewPending(context.n(k.i('new_pending'))), BrandTokens.success,
            () => context.go('${Routes.stores}?status=pending')),
      ]),
      const SizedBox(height: BrandTokens.sectionGap),
      SizedBox(
        height: 248,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: _SizeCard(rows: jsonList(data['by_size']), lookups: lookups, caption: periodLabel)),
          const SizedBox(width: BrandTokens.cardGap),
          Expanded(child: _CategoryCard(rows: jsonList(data['by_category']), lookups: lookups)),
        ]),
      ),
      const SizedBox(height: BrandTokens.sectionGap),
      SizedBox(
        height: 253,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 17, child: _VisitsCard(rows: jsonList(data['visits_per_day']), period: period)),
          const SizedBox(width: BrandTokens.cardGap),
          Expanded(flex: 10, child: _TopReps(rows: jsonList(data['top_reps']))),
        ]),
      ),
    ]);
  }
}

class _SizeCard extends StatelessWidget {
  const _SizeCard({required this.rows, required this.lookups, required this.caption});

  final List<Json> rows;
  final List<LookupOption> lookups;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final sizes = lookups.ofKind('store_size');
    int count(String code) => rows.where((r) => r.s('code') == code).fold(0, (a, r) => a + r.i('count'));
    final total = rows.fold<int>(0, (a, r) => a + r.i('count'));
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(title: l.storesBySize, trailing: Text(caption, style: BrandText.caption())),
        Expanded(
          child: Row(children: [
            DonutChart(
              size: 156,
              center: context.n(total),
              caption: l.totalStores,
              segments: [for (final s in sizes) (count(s.code).toDouble(), sizeColor(s.code))],
            ),
            const SizedBox(width: BrandTokens.s28),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final s in sizes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: BrandTokens.s6),
                    child: Row(children: [
                      DotLabel(label: s.label(context.isAr), color: sizeColor(s.code), style: BrandText.cellStrong(sizeColor(s.code))),
                      const Spacer(),
                      Text(l.nStores(context.n(count(s.code))), style: BrandText.cellStrong(sizeColor(s.code))),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.rows, required this.lookups});

  final List<Json> rows;
  final List<LookupOption> lookups;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cats = lookups.ofKind('store_category');
    int count(String code) => rows.where((r) => r.s('code') == code).fold(0, (a, r) => a + r.i('count'));
    final total = rows.fold<int>(0, (a, r) => a + r.i('count'));
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(title: l.storesByCategory, trailing: Text(l.nStores(context.n(total)), style: BrandText.caption())),
        const SizedBox(height: BrandTokens.s16),
        Expanded(
          child: ListView(children: [
            for (final c in cats)
              SizedBox(
                height: 36,
                child: Row(children: [
                  SizedBox(width: 120, child: Text(c.label(context.isAr), style: BrandText.cell(), overflow: TextOverflow.ellipsis)),
                  Expanded(child: LiquidProgress(value: total == 0 ? 0 : count(c.code) / total)),
                  SizedBox(width: 56, child: Text(context.n(count(c.code)), textAlign: TextAlign.end, style: BrandText.cellStrong(BrandTokens.yellow))),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _VisitsCard extends StatelessWidget {
  const _VisitsCard({required this.rows, required this.period});

  final List<Json> rows;
  final DashPeriod period;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = [
      for (final r in rows)
        () {
          final d = DateTime.parse(r.s('day'));
          return period == DashPeriod.month ? context.dateShort(d) : context.weekday(d);
        }(),
    ];
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(title: l.visitsPerDay, trailing: DotLabel(label: l.completedVisitsLegend, color: BrandTokens.mute)),
        const SizedBox(height: BrandTokens.s16),
        Expanded(
          child: rows.isEmpty
              ? EmptyView(text: l.noVisits)
              : LineChart(labels: labels, series: [LineSeries([for (final r in rows) r.i('visits').toDouble()], BrandTokens.yellow)]),
        ),
      ]),
    );
  }
}

class _TopReps extends StatelessWidget {
  const _TopReps({required this.rows});

  final List<Json> rows;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(
          title: l.topReps,
          trailing: InkWell(onTap: () => context.go(Routes.reports), child: Text(l.viewAll, style: BrandText.caption())),
        ),
        const SizedBox(height: BrandTokens.s8),
        Expanded(
          child: rows.isEmpty
              ? EmptyView(text: l.noResults)
              : ListView(children: [
                  for (var i = 0; i < rows.take(3).length; i++)
                    InkWell(
                      onTap: () => context.go(Routes.rep(rows[i].s('rep_id'))),
                      child: SizedBox(
                        height: 62,
                        child: Row(children: [
                          SizedBox(width: 44, child: Text((i + 1).toString().padLeft(2, '0'), style: BrandText.rank())),
                          const SizedBox(width: BrandTokens.s12),
                          Expanded(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(rows[i].s('rep_name'), style: BrandText.bodyStrong(), overflow: TextOverflow.ellipsis),
                              Text(rows[i].s('territory_name'), style: BrandText.caption()),
                            ]),
                          ),
                          Text(l.nVisits(context.n(rows[i].i('visits'))), style: BrandText.cellStrong(BrandTokens.yellow)),
                        ]),
                      ),
                    ),
                ]),
        ),
      ]),
    );
  }
}
