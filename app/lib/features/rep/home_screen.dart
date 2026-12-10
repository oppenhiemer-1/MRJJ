import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/local/local_db.dart';
import 'rep_providers.dart';
import 'rep_shell.dart';
import 'tracking/shift_tracker.dart';
import 'tracking/tracking_disclosure_screen.dart';
import 'widgets/rep_ui.dart';
import 'widgets/task_card.dart';

/// Stitch screen 2: greeting + sync drop, shift card, today's numbers, monthly targets, today's tasks.
class RepHomeScreen extends ConsumerWidget {
  const RepHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final user = ref.watch(repUserProvider);
    final territories = ref.watch(localTerritoriesProvider).value ?? const [];
    final today = ref.watch(todayCountsProvider).value ?? const TodayCounts(0, 0);
    final targets = ref.watch(targetProgressProvider).value ?? const [];
    final tasks = (ref.watch(tasksProvider).value ?? const <LocalTask>[]).where((t) => t.status == 'open').take(3).toList();
    final stores = ref.watch(storeNamesProvider).value ?? const {};
    int? daily(String metric) => targets.where((t) => t.target.metric == metric && t.target.period == 'daily').map((t) => t.target.targetValue).firstOrNull;
    final monthly = targets.where((t) => t.target.period != 'daily').toList();

    return RepPage(
      onRefresh: () => ref.read(syncControllerProvider.notifier).run(),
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
            Text(l.repHello(user.fullName), maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.headline()),
            if (territories.isNotEmpty)
              Text(territories.map((t) => context.isAr ? t.nameAr : (t.nameEn ?? t.nameAr)).join('، '),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.body()),
          ]),
        ),
        const SizedBox(width: RepTokens.sm),
        const _SyncDrop(),
      ]),
      children: [
        const _ShiftCard(),
        Row(children: [
          Expanded(child: _KpiCard(label: l.repStoresToday, value: today.stores, goal: daily('new_stores'))),
          const SizedBox(width: RepTokens.md),
          Expanded(child: _KpiCard(label: l.repVisitsTodayKpi, value: today.visits, goal: daily('visits'))),
        ]),
        if (monthly.isNotEmpty)
          RepCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(l.repTargets, style: RepText.headline())),
                Text(DateFormat.yMMMM(context.isAr ? 'ar' : 'en').format(DateTime.now()), style: RepText.labelSm(BrandTokens.mute)),
              ]),
              for (final t in monthly) ...[
                const SizedBox(height: RepTokens.lg),
                Row(children: [
                  Expanded(child: Text('${context.metricLabel(t.target.metric)} · ${context.periodLabel(t.target.period)}', style: RepText.label())),
                  Text('${context.n(t.achieved)} / ${context.n(t.target.targetValue)}', style: RepText.label(BrandTokens.yellow)),
                ]),
                const SizedBox(height: RepTokens.xs),
                RepLiquidBar(value: t.achieved / t.target.targetValue),
              ],
            ]),
          ),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RepSectionHeader(title: l.repTodayTasks, action: l.repSeeAll, onAction: () => context.go('/tasks')),
          const SizedBox(height: RepTokens.md),
          if (tasks.isEmpty)
            RepEmpty(text: l.repNoTasks, icon: Icons.task_alt)
          else
            for (final t in tasks) ...[
              TaskCard(task: t, store: stores[t.storeId], compact: true),
              const SizedBox(height: RepTokens.sm),
            ],
        ]),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.label, required this.value, this.goal});

  final String label;
  final int value;
  final int? goal;

  @override
  Widget build(BuildContext context) => RepCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: RepText.label(BrandTokens.mute)),
          const SizedBox(height: RepTokens.sm),
          Text(context.n(value), style: RepText.display()),
          const SizedBox(height: RepTokens.sm),
          Text(goal == null ? context.l.none : context.l.repDailyGoal(context.n(goal!)),
              style: RepText.labelSm(goal != null && value >= goal! ? BrandTokens.success : BrandTokens.mute)),
        ]),
      );
}

/// Drop-shaped sync indicator with the pending count (design header).
class _SyncDrop extends ConsumerWidget {
  const _SyncDrop();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(syncCountsProvider).value?.total ?? 0;
    return Semantics(
      button: true,
      label: context.l.repSyncPendingA11y(context.n(pending)),
      child: GestureDetector(
        onTap: () => context.go('/sync'),
        child: SizedBox(
          width: 52,
          height: 52,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              top: 4,
              child: Container(
                decoration: repBox(radius: RepTokens.radiusControl),
                child: const Icon(Icons.water_drop, color: BrandTokens.orange, size: 26),
              ),
            ),
            if (pending > 0)
              PositionedDirectional(
                top: -2,
                end: -6,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: RepTokens.xs),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: BrandTokens.yellow, borderRadius: BorderRadius.circular(999), border: Border.all(color: BrandTokens.line, width: 2)),
                  child: Text(context.n(pending), style: RepText.labelSm(BrandTokens.line)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _ShiftCard extends ConsumerWidget {
  const _ShiftCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final started = ref.watch(openShiftProvider).value?.startedAt;
    final on = started != null;
    final status = ref.watch(shiftTrackerProvider);
    final problem = !on
        ? null
        : switch (status) {
            TrackingStatus.servicesOff => l.repTrackingServicesOff,
            TrackingStatus.noPermission => l.repTrackingNoPermission,
            _ => null,
          };
    return RepCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? BrandTokens.success : BrandTokens.dim)),
                const SizedBox(width: RepTokens.sm),
                Text(on ? l.repShiftActive : l.repShiftOff, style: RepText.title()),
              ]),
              const SizedBox(height: RepTokens.xs),
              Text(on ? l.repShiftSince(context.time(started)) : l.repShiftHint, style: RepText.body()),
            ]),
          ),
          const SizedBox(width: RepTokens.md),
          RepButton(
            label: on ? l.repEndShift : l.repStartShift,
            expand: false,
            kind: on ? RepButtonKind.primary : RepButtonKind.success,
            onPressed: () => on ? endShift(ref) : startShift(context, ref),
          ),
        ]),
        if (problem != null) ...[
          const SizedBox(height: RepTokens.md),
          Row(children: [
            const Icon(Icons.location_off, size: 20, color: BrandTokens.danger),
            const SizedBox(width: RepTokens.sm),
            Expanded(child: Text(problem, style: RepText.body(BrandTokens.danger))),
            TextButton(
              onPressed: () {
                final source = ref.read(trackingSourceProvider);
                status == TrackingStatus.servicesOff ? source.openLocationSettings() : source.openSettings();
              },
              child: Text(l.repTrackingFix, style: RepText.label(BrandTokens.yellow)),
            ),
          ]),
        ],
      ]),
    );
  }
}
