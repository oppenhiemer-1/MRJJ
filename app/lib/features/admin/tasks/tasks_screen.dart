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
import '../../../widgets/brand_modal.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import '../dashboard/dashboard_screen.dart' show DashPeriod, periodRange;
import 'task_form.dart';

/// Board loads at most this many tasks (enough for every open task of a 30-rep team);
/// the table view pages through everything.
const _boardCap = 2000;

enum _Due { today, week }

/// Figma Tasks frame: heading with "+ new task", summary + filter chips + view toggle, and the
/// kanban board with one column per rep. The table view lists every task with keyset paging.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key, this.newForRep, this.repFilter});

  final String? newForRep;
  final String? repFilter;

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  bool _board = true;
  String? _priority;
  _Due? _due;
  String? _territory;
  String? _status = 'open';
  late String? _rep = widget.repFilter;
  final _rows = <TaskItem>[];
  String? _cursor;
  bool _loading = false;
  Object? _error;
  int _gen = 0;
  Json? _summary;

  @override
  void initState() {
    super.initState();
    _reload();
    if (widget.newForRep != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _newTask([widget.newForRep!]));
    }
  }

  Future<void> _reload() async {
    final g = ++_gen;
    setState(() {
      _rows.clear();
      _cursor = null;
      _error = null;
    });
    ref.read(adminApiProvider).tasksSummary().then<void>((s) {
      if (mounted) setState(() => _summary = s);
    }, onError: (Object _) {});
    await _load(g, first: true);
    // The board shows everything at once: keep paging until the cap.
    while (_board && mounted && g == _gen && _cursor != null && _rows.length < _boardCap) {
      await _load(g);
    }
  }

  Future<void> _load(int g, {bool first = false}) async {
    if (!first && (_loading || _cursor == null)) return;
    setState(() => _loading = true);
    final range = _due == null ? null : periodRange(_due == _Due.today ? DashPeriod.today : DashPeriod.week);
    try {
      final p = await ref.read(adminApiProvider).tasks(
            cursor: _cursor,
            assignedTo: _rep,
            status: _status,
            priority: _priority,
            territoryId: _territory,
            dueFrom: range?.start,
            dueTo: _due == _Due.week ? range!.start.add(const Duration(days: 6)) : range?.end,
            limit: 500,
          );
      if (!mounted || g != _gen) return;
      setState(() {
        _rows.addAll(p.items);
        _cursor = p.nextCursor;
      });
    } catch (e) {
      if (mounted && g == _gen) setState(() => _error = e);
    } finally {
      if (mounted && g == _gen) setState(() => _loading = false);
    }
  }

  Future<void> _newTask(List<String> reps) async {
    if (await BrandModal.show<bool>(context, NewTaskModal(repIds: reps)) == true) _reload();
  }

  Future<void> _act(TaskItem t, String a) async {
    final l = context.l;
    final api = ref.read(adminApiProvider);
    try {
      switch (a) {
        case 'done' || 'open' || 'cancelled':
          await api.updateTask(t.id, {'status': a});
        case 'delete':
          if (!await confirmDialog(context, l.deleteTaskConfirm, action: l.delete, danger: true)) return;
          await api.deleteTask(t.id);
      }
      await _reload();
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    }
  }

  List<PopupMenuEntry<String>> _menu(TaskItem t) {
    final l = context.l;
    return [
      if (t.status == 'open') PopupMenuItem(value: 'done', child: Text(l.markDone, style: BrandText.body(BrandTokens.success))),
      if (t.status == 'open') PopupMenuItem(value: 'cancelled', child: Text(l.cancelTask, style: BrandText.body())),
      if (t.status != 'open') PopupMenuItem(value: 'open', child: Text(l.reopen, style: BrandText.body())),
      PopupMenuItem(value: 'delete', child: Text(l.delete, style: BrandText.body(BrandTokens.danger))),
    ];
  }

  void _set(VoidCallback f) {
    f();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navTasks, subtitle: l.tasksTagline, actions: [
          BrandButton(label: l.newTask, width: 145, onPressed: () => _newTask(_rep == null ? const [] : [_rep!])),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        SizedBox(
          height: BrandTokens.controlHeight,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            BrandButton.secondary(label: _board ? l.tableView : l.boardView, width: 130, onPressed: () => _set(() => _board = !_board)),
            const SizedBox(width: BrandTokens.s10),
            FilterDropdownChip<String>(
              label: l.allTerritories,
              allLabel: l.allTerritories,
              value: _territory,
              options: [for (final t in territories) (t.id, t.name(ar))],
              onSelected: (v) => _set(() => _territory = v),
            ),
            const SizedBox(width: BrandTokens.s10),
            FilterDropdownChip<_Due>(
              label: l.allDates,
              allLabel: l.allDates,
              value: _due,
              options: [(_Due.today, l.dueToday), (_Due.week, l.dueThisWeek)],
              onSelected: (v) => _set(() => _due = v),
            ),
            const SizedBox(width: BrandTokens.s10),
            FilterDropdownChip<String>(
              label: l.allPriorities,
              allLabel: l.allPriorities,
              value: _priority,
              options: [for (final p in const ['high', 'normal', 'low']) (p, context.priorityLabel(p))],
              onSelected: (v) => _set(() => _priority = v),
            ),
            const SizedBox(width: BrandTokens.s10),
            FilterDropdownChip<String>(
              label: l.allTaskStatuses,
              allLabel: l.allTaskStatuses,
              value: _status,
              options: [for (final s in const ['open', 'done', 'cancelled']) (s, context.statusLabel(s))],
              onSelected: (v) => _set(() => _status = v),
            ),
            const SizedBox(width: BrandTokens.s10),
            FilterDropdownChip<String>(
              label: l.allReps,
              allLabel: l.allReps,
              value: _rep,
              options: [for (final r in reps) (r.id, r.fullName)],
              onSelected: (v) => _set(() => _rep = v),
            ),
            const Spacer(),
            if (_summary != null) Text(l.tasksSubtitle(context.n(_summary!.i('open')), context.n(_summary!.i('overdue'))), style: BrandText.cell(BrandTokens.mute)),
          ]),
        ),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: _error != null && _rows.isEmpty
              ? ErrorView(error: _error!, onRetry: _reload)
              : _board
                  ? _boardView(context, reps)
                  : _tableView(context),
        ),
      ]),
    );
  }

  Widget _boardView(BuildContext context, List<AppUser> reps) {
    final l = context.l;
    if (_rows.isEmpty && _loading) return const LoadingView();
    final byRep = <String, List<TaskItem>>{};
    for (final t in _rows) {
      (byRep[t.assignedTo] ??= []).add(t);
    }
    // Reps with tasks first (most tasks first), then the rest so every rep can get a task.
    final shown = _rep != null ? reps.where((r) => r.id == _rep).toList() : [...reps.where((r) => r.isActive)];
    shown.sort((a, b) {
      final c = (byRep[b.id]?.length ?? 0).compareTo(byRep[a.id]?.length ?? 0);
      return c != 0 ? c : a.fullName.compareTo(b.fullName);
    });
    if (shown.isEmpty) return EmptyView(text: l.noTasks);
    final territories = {for (final t in ref.watch(territoriesProvider).value ?? const <Territory>[]) t.id: t.name(context.isAr)};
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: shown.length,
      separatorBuilder: (_, _) => const SizedBox(width: BrandTokens.sectionGap),
      itemBuilder: (context, i) {
        final r = shown[i];
        final tasks = byRep[r.id] ?? const <TaskItem>[];
        return SizedBox(
          width: 274,
          child: BrandCard(
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12, vertical: BrandTokens.s16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              InkWell(
                onTap: () => context.go(Routes.rep(r.id)),
                child: SizedBox(
                  height: 40,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.fullName, style: BrandText.cardTitle().copyWith(fontSize: 15, height: 24 / 15), overflow: TextOverflow.ellipsis),
                        Text(r.territoryIds.map((id) => territories[id] ?? '').where((s) => s.isNotEmpty).take(2).join('، '),
                            style: BrandText.micro(), overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    Text(context.n(tasks.length), style: BrandText.panelTitle(BrandTokens.yellow).copyWith(fontSize: 18)),
                  ]),
                ),
              ),
              const SizedBox(height: BrandTokens.s12),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (final t in tasks) ...[
                    _TaskCard(task: t, menu: _menu(t), onAction: (a) => _act(t, a)),
                    const SizedBox(height: BrandTokens.s12),
                  ],
                  BrandButton.secondary(label: l.addTaskForRep, height: 38, onPressed: () => _newTask([r.id])),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _tableView(BuildContext context) {
    final l = context.l;
    return BrandCard(
      padding: const EdgeInsets.all(BrandTokens.s12),
      child: BrandTable<TaskItem>(
        rows: _rows,
        rowKey: (t) => t.id,
        hasMore: _cursor != null,
        loadingMore: _loading,
        onLoadMore: () => _load(_gen),
        empty: EmptyView(text: l.noTasks),
        columns: [
          BrandColumn(label: l.colTitle, flex: 4, cell: (t) => cellText(t.title, strong: true)),
          BrandColumn(label: l.colRep, flex: 2, cell: (t) => cellText(t.assigneeName)),
          BrandColumn(label: l.colType, flex: 2, cell: (t) => cellText(context.taskTypeLabel(t.type), color: BrandTokens.mute)),
          BrandColumn(label: l.colStore, flex: 3, cell: (t) => cellText(t.storeName ?? t.territoryName ?? l.none, color: BrandTokens.mute)),
          BrandColumn(
            label: l.colPriority,
            flex: 2,
            cell: (t) => DotLabel(label: context.priorityLabel(t.priority), color: priorityColor(t.priority), style: BrandText.cellStrong(priorityColor(t.priority))),
          ),
          BrandColumn(
            label: l.colDue,
            flex: 2,
            cell: (t) => cellText(t.dueDate == null ? l.noDue : context.date(t.dueDate!), color: t.overdue ? BrandTokens.danger : BrandTokens.white),
          ),
          BrandColumn(
            label: l.colStatus,
            width: 120,
            cell: (t) => StatusPill(
              label: t.overdue ? l.overdue : context.statusLabel(t.status),
              color: t.overdue ? BrandTokens.danger : StatusPill.colorFor(t.status),
            ),
          ),
          BrandColumn(
            label: '',
            width: 44,
            cell: (t) => PopupMenuButton<String>(
              tooltip: '',
              icon: const Icon(Icons.more_vert, color: BrandTokens.mute, size: 20),
              itemBuilder: (_) => _menu(t),
              onSelected: (a) => _act(t, a),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma "Task card" (250 wide): priority, title, location, due, status.
class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.menu, required this.onAction});

  final TaskItem task;
  final List<PopupMenuEntry<String>> menu;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = task;
    final pc = priorityColor(t.priority);
    final location = [t.territoryName, t.storeName].whereType<String>().join(' • ');
    return PopupMenuButton<String>(
      tooltip: '',
      itemBuilder: (_) => menu,
      onSelected: onAction,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: BrandTokens.s12),
        decoration: BoxDecoration(color: BrandTokens.ink, borderRadius: BorderRadius.circular(BrandTokens.radiusControl)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DotLabel(label: l.priorityBadge(context.priorityLabel(t.priority)), color: pc, style: BrandText.microStrong(pc)),
          const SizedBox(height: BrandTokens.s6),
          Text(t.title, style: BrandText.bodyStrong(), maxLines: 2, overflow: TextOverflow.ellipsis),
          if (location.isNotEmpty) ...[
            const SizedBox(height: BrandTokens.s6),
            Text(location, style: BrandText.micro(), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: BrandTokens.s6),
          Text(
            t.dueDate == null ? l.noDue : l.dueOn(context.date(t.dueDate!)),
            style: BrandText.captionStrong(t.overdue ? BrandTokens.danger : BrandTokens.yellow),
          ),
          const SizedBox(height: BrandTokens.s6),
          Text(
            '${t.overdue ? l.overdue : context.statusLabel(t.status)}  •  ${context.taskTypeLabel(t.type)}',
            style: BrandText.micro(t.overdue ? BrandTokens.danger : BrandTokens.mute),
          ),
        ]),
      ),
    );
  }
}
