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
import '../../../widgets/liquid_progress.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import 'reps_screen.dart';

typedef RepProfileData = ({AppUser user, Json summary, Track track, LiveRep? live});

final repProfileProvider = FutureProvider.autoDispose.family<RepProfileData, String>((ref, id) async {
  final api = ref.watch(adminApiProvider);
  final results = await Future.wait([api.user(id), api.repSummary(id), api.track(id, DateTime.now()), api.liveReps()]);
  final live = (results[3] as ({List<LiveRep> reps, int lostMinutes})).reps.where((r) => r.repId == id).firstOrNull;
  return (user: results[0] as AppUser, summary: results[1] as Json, track: results[2] as Track, live: live);
});

/// Figma Rep profile frame: identity + today's shift card, current-period targets with liquid
/// bars, today's visits table, and the open-tasks column.
class RepProfileScreen extends ConsumerWidget {
  const RepProfileScreen({super.key, required this.repId});

  final String repId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final data = ref.watch(repProfileProvider(repId));
    final user = data.value?.user;
    // Editing users is admin-only on the server; supervisors get no menu rather than refusals.
    final isAdmin = ref.watch(sessionProvider).value?.role == Role.admin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(
          title: l.repProfileTitle,
          subtitle: l.breadcrumb(l.navReps, user?.fullName ?? ''),
          actions: [
            // Figma 3:17: primary action nearest the title, then the map link.
            BrandButton(label: l.assignTask, onPressed: () => context.go('${Routes.tasks}?new_for=$repId')),
            BrandButton.secondary(label: l.viewOnMap, onPressed: () => context.go('${Routes.map}?rep=$repId')),
            if (user != null && isAdmin)
              PopupMenuButton<String>(
                tooltip: '',
                itemBuilder: (_) => userActionItems(context, user),
                onSelected: (a) async {
                  try {
                    if (await runUserAction(context, ref, user, a)) ref.invalidate(repProfileProvider(repId));
                  } catch (e) {
                    if (context.mounted) toast(context, context.errorText(e), error: true);
                  }
                },
                child: Container(
                  width: BrandTokens.controlHeight,
                  height: BrandTokens.controlHeight,
                  decoration: BoxDecoration(color: BrandTokens.ink3, borderRadius: BorderRadius.circular(BrandTokens.radiusControl)),
                  child: const Icon(Icons.more_horiz, color: BrandTokens.white),
                ),
              ),
          ],
        ),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: switch (data) {
            AsyncData(:final value) => _Body(d: value),
            AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(repProfileProvider(repId))),
            _ => const LoadingView(),
          },
        ),
      ]),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.d});

  final RepProfileData d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final ar = context.isAr;
    final u = d.user;
    final s = d.summary;
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final terrNames = territories.where((t) => u.territoryIds.contains(t.id)).map((t) => t.name(ar)).join('، ');
    final shift = s['shift'] is Map ? Json.from(s['shift'] as Map) : null;
    final shiftStart = shift?.dt('started_at');
    final shiftEnd = shift?.dt('ended_at');
    final today = DateTime.now();
    final shiftToday = shiftStart != null && shiftStart.year == today.year && shiftStart.month == today.month && shiftStart.day == today.day;
    final visits = jsonList(s['visits_today']);
    final tasks = jsonList(s['open_tasks']);
    final targets = jsonList(s['targets']).map(TargetProgress.fromJson).toList();
    final completed = visits.where((v) => v['check_out_at'] != null).length;
    final live = d.live;
    final (String liveText, Color liveColor) = live == null || !live.onShift
        ? (l.offShift, BrandTokens.mute)
        : live.signalLost
            ? (l.signalLost, BrandTokens.danger)
            : (l.connectedNow, BrandTokens.success);

    Widget stat(String value, String label) => SizedBox(
          width: 92,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(value, style: BrandText.bigNumber().copyWith(fontSize: 27, height: 43 / 27)),
            Text(label, style: BrandText.caption(), textAlign: TextAlign.center),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BrandCard(
        child: SizedBox(
          height: 140,
          child: Row(children: [
            Container(
              width: 96,
              height: 110,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: BrandTokens.ink3, borderRadius: BorderRadius.circular(BrandTokens.radiusControl)),
              child: Text(u.fullName.isEmpty ? '' : u.fullName.characters.first, style: BrandText.kpiValue()),
            ),
            const SizedBox(width: BrandTokens.s12),
            Expanded(
              flex: 4,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.fullName, style: BrandText.pageTitle().copyWith(fontSize: 25, height: 40 / 25), overflow: TextOverflow.ellipsis),
                Text('${context.roleLabel(u.role.name)}  •  ${u.username}', style: BrandText.cell(BrandTokens.mute)),
                if (u.phone != null) Text(u.phone!, style: BrandText.cell(), textDirection: TextDirection.ltr),
                Text(terrNames.isEmpty ? l.none : terrNames, style: BrandText.micro(), overflow: TextOverflow.ellipsis),
              ]),
            ),
            Expanded(
              flex: 3,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                stat(context.n(s.i('visits_today_count')), l.statVisitsToday),
                stat(context.n(s.i('stores_today')), l.statStoresToday),
                stat(context.n(s.i('visits_month')), l.statVisitsMonth),
              ]),
            ),
            const SizedBox(width: BrandTokens.s28),
            Expanded(
              flex: 3,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(l.todayShift, style: BrandText.bodyStrong(BrandTokens.success)),
                  const SizedBox(width: BrandTokens.s8),
                  DotLabel(label: liveText, color: liveColor, style: BrandText.bodyStrong(liveColor)),
                ]),
                if (!shiftToday)
                  Text(l.noShift, style: BrandText.pageTitle(BrandTokens.mute).copyWith(fontSize: 25, height: 40 / 25))
                else ...[
                  Text(
                    '${context.time(shiftStart)} — ${shiftEnd == null ? l.shiftNow : context.time(shiftEnd)}',
                    style: BrandText.pageTitle(BrandTokens.yellow).copyWith(fontSize: 25, height: 40 / 25),
                  ),
                  Text(l.inFieldFor(context.duration((shiftEnd ?? DateTime.now()).difference(shiftStart))), style: BrandText.cell(BrandTokens.mute)),
                ],
                Text(
                  '${live?.territoryName ?? terrNames}  |  ${l.distanceKm(context.n(d.track.distanceM / 1000, decimals: 1))}',
                  style: BrandText.caption(),
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
          ]),
        ),
      ),
      const SizedBox(height: BrandTokens.sectionGap),
      Expanded(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              BrandCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  CardHeading(title: l.monthlyTargets),
                  const SizedBox(height: BrandTokens.s12),
                  if (targets.isEmpty)
                    SizedBox(height: 65, child: EmptyView(text: l.noTargets))
                  else
                    Wrap(spacing: 28, runSpacing: BrandTokens.s12, children: [
                      for (final t in targets.take(6))
                        SizedBox(
                          width: 236,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            Row(children: [
                              Expanded(child: Text('${context.metricLabel(t.metric)} • ${context.periodLabel(t.period)}', style: BrandText.caption())),
                              Text(l.targetLine(context.n(t.achieved), context.n(t.targetValue)), style: BrandText.sectionTitle(BrandTokens.yellow)),
                            ]),
                            const SizedBox(height: BrandTokens.s8),
                            LiquidProgress(value: t.targetValue == 0 ? 0 : t.achieved / t.targetValue),
                          ]),
                        ),
                    ]),
                ]),
              ),
              const SizedBox(height: BrandTokens.sectionGap),
              Expanded(child: _VisitsTable(visits: visits, completed: completed)),
            ]),
          ),
          const SizedBox(width: BrandTokens.cardGap),
          SizedBox(width: 328, child: _Tasks(tasks: tasks, open: s.i('tasks_open'), done: s.i('tasks_done_month'), repId: u.id)),
        ]),
      ),
    ]);
  }
}

class _VisitsTable extends StatelessWidget {
  const _VisitsTable({required this.visits, required this.completed});

  final List<Json> visits;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget row(List<Widget> cells, {Color? color, double height = 43}) => Container(
          height: height,
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12),
          decoration: color == null ? const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.ink3))) : null,
          child: Row(children: [
            Expanded(flex: 300, child: cells[0]),
            Expanded(flex: 135, child: cells[1]),
            Expanded(flex: 130, child: cells[2]),
            Expanded(flex: 125, child: cells[3]),
          ]),
        );
    final h = BrandText.captionStrong(BrandTokens.yellow);
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeading(title: l.todayVisits, trailing: Text(l.completedVisitsN(context.n(completed)), style: BrandText.caption(BrandTokens.success))),
        const SizedBox(height: BrandTokens.s8),
        row([Text(l.colStore, style: h), Text(l.colArrival, style: h), Text(l.colDuration, style: h), Text(l.colStatus, style: h)],
            color: BrandTokens.inkDeep, height: 38),
        Expanded(
          child: visits.isEmpty
              ? EmptyView(text: l.noVisits)
              : ListView(children: [
                  for (final v in visits)
                    () {
                      final inAt = v.dt('check_in_at');
                      final outAt = v.dt('check_out_at');
                      final open = outAt == null;
                      return InkWell(
                        onTap: () => context.go(Uri(path: Routes.stores, queryParameters: {'q': v.s('store_name')}).toString()),
                        child: row([
                          Text(v.s('store_name'), style: BrandText.caption(BrandTokens.white), overflow: TextOverflow.ellipsis),
                          Text(inAt == null ? l.none : context.time(inAt), style: BrandText.caption(BrandTokens.white)),
                          Text(open || inAt == null ? l.none : context.duration(outAt.difference(inAt)), style: BrandText.caption(BrandTokens.white)),
                          Text(
                            open ? l.visitOpen : (v['auto_closed'] == true ? l.autoClosed : l.visitDone),
                            style: BrandText.caption(open ? BrandTokens.yellow : (v['auto_closed'] == true ? BrandTokens.orange : BrandTokens.success)),
                          ),
                        ]),
                      );
                    }(),
                ]),
        ),
      ]),
    );
  }
}

class _Tasks extends StatelessWidget {
  const _Tasks({required this.tasks, required this.open, required this.done, required this.repId});

  final List<Json> tasks;
  final int open;
  final int done;
  final String repId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return BrandCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.todayTasks, style: BrandText.panelTitle().copyWith(fontSize: 18)),
        Text(l.tasksOpenDone(context.n(open), context.n(done)), style: BrandText.cell(BrandTokens.mute)),
        const SizedBox(height: BrandTokens.s12),
        Expanded(
          child: tasks.isEmpty
              ? EmptyView(text: l.noOpenTasks)
              : ListView.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: BrandTokens.s12),
                  itemBuilder: (context, i) {
                    final t = tasks[i];
                    final due = t['due_date'] == null ? null : DateTime.tryParse(t.s('due_date'));
                    final today = DateTime.now();
                    final overdue = due != null && due.isBefore(DateTime(today.year, today.month, today.day));
                    final color = overdue || t.s('priority') == 'high' ? BrandTokens.danger : (t.s('priority') == 'normal' ? BrandTokens.yellow : BrandTokens.mute);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: BrandTokens.s12),
                      decoration: BoxDecoration(color: BrandTokens.ink, borderRadius: BorderRadius.circular(BrandTokens.radiusControl)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.s('title'), style: BrandText.bodyStrong(), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: BrandTokens.s6),
                        Text(due == null ? l.noDue : l.dueOn(context.date(due)), style: BrandText.caption(color)),
                        Text(
                          overdue ? l.overdue : '${context.taskTypeLabel(t.s('type'))} • ${l.priorityBadge(context.priorityLabel(t.s('priority')))}',
                          style: BrandText.micro(color),
                        ),
                      ]),
                    );
                  },
                ),
        ),
        const SizedBox(height: BrandTokens.s12),
        BrandButton.secondary(label: l.viewAllTasks, height: 40, onPressed: () => context.go('${Routes.tasks}?rep=$repId')),
      ]),
    );
  }
}
