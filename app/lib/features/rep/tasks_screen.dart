import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import 'rep_providers.dart';
import 'widgets/rep_ui.dart';
import 'widgets/task_card.dart';

/// Stitch screen 11: open / done tabs (plan 10.7).
class RepTasksScreen extends ConsumerStatefulWidget {
  const RepTasksScreen({super.key});

  @override
  ConsumerState<RepTasksScreen> createState() => _RepTasksScreenState();
}

class _RepTasksScreenState extends ConsumerState<RepTasksScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = ref.watch(tasksProvider).value ?? const [];
    final stores = ref.watch(storeNamesProvider).value ?? const {};
    final open = all.where((t) => t.status == 'open').toList();
    final done = all.where((t) => t.status == 'done').toList().reversed.toList();
    final list = _done ? done : open;

    Widget tab(bool isDone, String label) => Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _done = isDone),
            child: AnimatedContainer(
              duration: RepTokens.motion,
              height: 44,
              alignment: Alignment.center,
              decoration: _done == isDone
                  ? repBox(color: BrandTokens.yellow, radius: RepTokens.radiusControl - 4)
                  : const BoxDecoration(),
              child: Text(label, style: RepText.label(_done == isDone ? BrandTokens.line : BrandTokens.mute)),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, RepTokens.xl),
      children: [
        Text(l.repTasksTitle, style: RepText.headlineLg()),
        const SizedBox(height: RepTokens.lg),
        Container(
          padding: const EdgeInsets.all(RepTokens.xs),
          decoration: repBox(radius: RepTokens.radiusControl),
          child: Row(children: [
            tab(false, l.repOpenCount(context.n(open.length))),
            const SizedBox(width: RepTokens.xs),
            tab(true, l.repDoneCount(context.n(done.length))),
          ]),
        ),
        const SizedBox(height: RepTokens.lg),
        if (list.isEmpty)
          RepEmpty(text: _done ? l.repNoDoneTasks : l.repNoTasks, icon: Icons.task_alt)
        else
          for (final t in list) ...[
            TaskCard(
              task: t,
              store: stores[t.storeId],
              onToggle: () => ref.read(repRepositoryProvider).setTaskDone(t.id, t.status != 'done').then((_) => ref.read(syncControllerProvider.notifier).afterLocalWrite()),
            ),
            const SizedBox(height: RepTokens.md),
          ],
      ],
    );
  }
}
