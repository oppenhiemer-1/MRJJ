import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../rep/rep_shell.dart';
import '../rep/widgets/rep_ui.dart';
import 'manager_providers.dart';
import 'manager_routes.dart';
import 'widgets/manager_ui.dart';

/// Manager Summary tab (plan 11): the Windows dashboard's headline KPIs for today, this week or
/// this month, who is in the field right now, and the top reps.
class ManagerSummaryScreen extends ConsumerWidget {
  const ManagerSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final user = ref.watch(sessionProvider).value;
    final period = ref.watch(managerPeriodProvider);
    final summary = ref.watch(managerSummaryProvider);
    final live = ref.watch(liveRepsProvider).value?.reps;

    return RepPage(
      onRefresh: () async {
        ref.invalidate(liveRepsProvider);
        await ref.refresh(managerSummaryProvider.future).catchError((_) => <String, dynamic>{});
      },
      header: Row(children: [
        Container(
          width: 64,
          height: 40,
          padding: const EdgeInsets.all(RepTokens.xs),
          decoration: repBox(radius: RepTokens.radiusControl),
          child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain),
        ),
        const SizedBox(width: RepTokens.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.repHello(user?.fullName ?? ''), maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.headline()),
            if (user != null) Text(context.roleLabel(user.role.name), style: RepText.body()),
          ]),
        ),
        const SizedBox(width: RepTokens.sm),
        RepIconButton(icon: Icons.logout, tooltip: l.logout, iconColor: BrandTokens.danger, onPressed: () => ref.read(sessionProvider.notifier).logout()),
      ]),
      children: [
        Row(children: [
          for (final (p, label) in [(DashPeriod.today, l.periodToday), (DashPeriod.week, l.periodWeek), (DashPeriod.month, l.periodMonth)]) ...[
            if (p != DashPeriod.today) const SizedBox(width: RepTokens.sm),
            Expanded(child: RepChip(label: label, selected: period == p, expand: true, onTap: () => ref.read(managerPeriodProvider.notifier).set(p))),
          ],
        ]),
        if (summary.hasError && summary.hasValue) ManagerStaleBanner(error: summary.error!),
        managerAsync(summary, data: (data) => _Kpis(data: data), onRetry: () => ref.invalidate(managerSummaryProvider)),
        if (live != null) _LiveNow(reps: live),
        if (summary.value case final data?) _TopReps(rows: jsonList(data['top_reps'])),
      ],
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.data});

  final Json data;

  (String, Color) _delta(BuildContext context, int now, int prev) {
    final l = context.l;
    if (prev == 0 || now == prev) return (l.kpiFlat, BrandTokens.mute);
    final p = double.parse(((now - prev) / prev * 100).abs().toStringAsFixed(1));
    return now > prev ? (l.kpiUp(context.pct(p)), BrandTokens.success) : (l.kpiDown(context.pct(p)), BrandTokens.danger);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final k = data['kpis'] is Map ? Json.from(data['kpis'] as Map) : const <String, dynamic>{};
    final stores = _delta(context, k.i('new_stores'), k.i('prev_new_stores'));
    final visits = _delta(context, k.i('visits'), k.i('prev_visits'));
    final share = k.i('total_reps') == 0 ? 0 : (k.i('active_reps') / k.i('total_reps') * 100).round();
    Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: a), const SizedBox(width: RepTokens.md), Expanded(child: b)]),
        );
    return Column(children: [
      row(
        ManagerKpiCard(label: l.kpiNewStores, value: context.n(k.i('new_stores')), note: stores.$1, noteColor: stores.$2, onTap: () => context.go(ManagerRoutes.stores)),
        ManagerKpiCard(label: l.kpiVisits, value: context.n(k.i('visits')), note: visits.$1, noteColor: visits.$2),
      ),
      const SizedBox(height: RepTokens.md),
      row(
        ManagerKpiCard(
          label: l.kpiActiveReps,
          value: '${context.n(k.i('active_reps'))} / ${context.n(k.i('total_reps'))}',
          note: l.mgrActiveShare(context.pct(share)),
          onTap: () => context.go(ManagerRoutes.reps),
        ),
        ManagerKpiCard(
          label: l.kpiPending,
          value: context.n(k.i('pending')),
          note: l.kpiNewPending(context.n(k.i('new_pending'))),
          noteColor: BrandTokens.orange,
        ),
      ),
    ]);
  }
}

class _LiveNow extends StatelessWidget {
  const _LiveNow({required this.reps});

  final List<LiveRep> reps;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final on = reps.where((r) => r.onShift && !r.signalLost).length;
    final lost = reps.where((r) => r.signalLost).length;
    Widget stat(String label, int n, Color c) => Expanded(
          child: Row(children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: BrandTokens.line))),
            const SizedBox(width: RepTokens.sm),
            Text(context.n(n), style: RepText.headline(BrandTokens.yellow)),
            const SizedBox(width: RepTokens.xs),
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.label(BrandTokens.mute))),
          ]),
        );
    return RepCard(
      onTap: () => context.go(ManagerRoutes.reps),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.mgrLiveNow, style: RepText.headline()),
        const SizedBox(height: RepTokens.md),
        Row(children: [stat(l.onShift, on, BrandTokens.success), stat(l.signalLost, lost, BrandTokens.danger)]),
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
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RepSectionHeader(title: l.topReps),
      const SizedBox(height: RepTokens.md),
      if (rows.isEmpty)
        RepEmpty(text: l.noVisits, icon: Icons.emoji_events_outlined)
      else
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: RepTokens.sm),
          RepCard(
            padding: const EdgeInsets.all(RepTokens.md),
            onTap: () => context.go(ManagerRoutes.mapForRep(rows[i].s('rep_id'))),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: repBox(color: i == 0 ? BrandTokens.yellow : BrandTokens.ink3, radius: 999),
                child: Text(context.n(i + 1), style: RepText.label(i == 0 ? BrandTokens.line : BrandTokens.white)),
              ),
              const SizedBox(width: RepTokens.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(rows[i].s('rep_name'), maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.title()),
                  if (rows[i].s('territory_name').isNotEmpty) Text(rows[i].s('territory_name'), maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.body()),
                ]),
              ),
              Text(l.nVisits(context.n(rows[i].i('visits'))), style: RepText.label(BrandTokens.yellow)),
            ]),
          ),
        ],
    ]);
  }
}
