import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/models.dart';
import '../rep/widgets/rep_ui.dart';
import 'manager_providers.dart';
import 'manager_routes.dart';
import 'widgets/manager_ui.dart';

/// Manager Reps tab (plan 11): the team with today's visits and stores and when each rep was
/// last seen; signal-lost reps first. Tapping a rep shows them on the map.
class ManagerRepsScreen extends ConsumerStatefulWidget {
  const ManagerRepsScreen({super.key});

  @override
  ConsumerState<ManagerRepsScreen> createState() => _ManagerRepsScreenState();
}

class _ManagerRepsScreenState extends ConsumerState<ManagerRepsScreen> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final live = ref.watch(liveRepsProvider);
    final all = live.value?.reps ?? const <LiveRep>[];
    final q = _q.trim().toLowerCase();
    final reps = sortReps(all.where((r) => q.isEmpty || r.fullName.toLowerCase().contains(q) || (r.territoryName ?? '').toLowerCase().contains(q)));
    final active = all.where((r) => r.onShift && !r.signalLost).length;
    final lost = all.where((r) => r.signalLost).length;

    return RefreshIndicator(
      color: BrandTokens.yellow,
      backgroundColor: BrandTokens.ink2,
      onRefresh: () async {
        await ref.refresh(liveRepsProvider.future).catchError((_) => (reps: const <LiveRep>[], lostMinutes: 0));
      },
      child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
          sliver: SliverList.list(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text(l.mgrTabReps, style: RepText.headlineLg())),
              if (live.hasValue) Text(l.repsActiveOffline(context.n(active), context.n(lost)), style: RepText.label(lost > 0 ? BrandTokens.danger : BrandTokens.success)),
            ]),
            const SizedBox(height: RepTokens.lg),
            ManagerSearchField(controller: _search, hint: l.repSearchHint, onChanged: (v) => setState(() => _q = v)),
            const SizedBox(height: RepTokens.lg),
            if (live.hasError && live.hasValue) ...[ManagerStaleBanner(error: live.error!), const SizedBox(height: RepTokens.md)],
          ]),
        ),
        if (!live.hasValue)
          SliverFillRemaining(hasScrollBody: false, child: managerAsync(live, data: (_) => const SizedBox.shrink(), onRetry: () => ref.invalidate(liveRepsProvider)))
        else if (reps.isEmpty)
          SliverToBoxAdapter(child: RepEmpty(text: all.isEmpty ? l.mgrNoReps : l.noResults, icon: Icons.groups_outlined))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(RepTokens.margin, 0, RepTokens.margin, RepTokens.xl),
            sliver: SliverList.separated(
              itemCount: reps.length,
              separatorBuilder: (_, _) => const SizedBox(height: RepTokens.md),
              itemBuilder: (context, i) => ManagerRepCard(rep: reps[i]),
            ),
          ),
      ]),
    );
  }
}

/// Rep row: name and status, territory and last seen, today's visits and stores.
class ManagerRepCard extends StatelessWidget {
  const ManagerRepCard({super.key, required this.rep});

  final LiveRep rep;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (label, color) = repStatus(context, signalLost: rep.signalLost, onShift: rep.onShift);
    final seen = rep.recordedAt == null ? l.neverSeen : l.lastSeenAgo(context.ago(rep.recordedAt));
    return RepCard(
      onTap: () => context.go(ManagerRoutes.mapForRep(rep.repId)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rep.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.titleLg()),
              Text(
                [if (rep.territoryName != null) rep.territoryName!, seen].join(' • '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RepText.body(rep.signalLost ? BrandTokens.danger : BrandTokens.mute),
              ),
              if (rep.battery != null) Text(l.batteryPct(context.n(rep.battery!)), style: RepText.labelSm(BrandTokens.mute)),
            ]),
          ),
          const SizedBox(width: RepTokens.sm),
          RepPill(label: label, color: color, textColor: color == BrandTokens.ink3 ? BrandTokens.white : BrandTokens.line),
        ]),
        const SizedBox(height: RepTokens.md),
        Container(height: 1, color: BrandTokens.ink3),
        const SizedBox(height: RepTokens.sm),
        Row(children: [
          Expanded(child: _Stat(label: l.repVisitsTodayKpi, value: context.n(rep.visitsToday))),
          const SizedBox(width: RepTokens.md),
          Expanded(child: _Stat(label: l.repStoresToday, value: context.n(rep.storesToday))),
        ]),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(value, style: RepText.headline(BrandTokens.yellow)),
        const SizedBox(width: RepTokens.xs),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.labelSm(BrandTokens.mute))),
      ]);
}
