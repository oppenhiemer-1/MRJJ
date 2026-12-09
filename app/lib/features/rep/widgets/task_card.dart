import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/local/local_db.dart';
import 'rep_ui.dart';

/// Task row (Stitch screens 2 and 11). Tapping a store task opens that store (plan 10.7).
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, this.store, this.compact = false, this.onToggle});

  final LocalTask task;
  final LocalStore? store;
  final bool compact;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final done = task.status == 'done';
    final due = task.dueDate == null ? null : DateTime.tryParse(task.dueDate!);
    final meta = [
      if (store != null) store!.name,
      if (due != null) l.repDue(context.dateShort(due)),
    ].join(' • ');
    return RepCard(
      padding: const EdgeInsets.all(RepTokens.md),
      onTap: store == null ? null : () => context.push('/stores/${store!.id}'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (onToggle != null) ...[
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 28,
              height: 28,
              decoration: repBox(color: done ? BrandTokens.success : BrandTokens.ink3, radius: 8),
              child: done ? const Icon(Icons.check, size: 18, color: BrandTokens.line) : null,
            ),
          ),
          const SizedBox(width: RepTokens.md),
        ],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title,
                style: RepText.title(done ? BrandTokens.mute : BrandTokens.white)
                    .copyWith(decoration: done ? TextDecoration.lineThrough : null, decorationColor: BrandTokens.mute)),
            if (!compact && (task.description ?? '').isNotEmpty) ...[
              const SizedBox(height: RepTokens.xs),
              Text(task.description!, style: RepText.body()),
            ],
            if (meta.isNotEmpty) ...[
              const SizedBox(height: RepTokens.xs),
              Text(meta, style: RepText.body()),
            ],
          ]),
        ),
        const SizedBox(width: RepTokens.sm),
        RepPill(
          label: context.priorityLabel(task.priority),
          color: RepPill.forPriority(task.priority),
          textColor: task.priority == 'low' ? BrandTokens.white : BrandTokens.line,
        ),
      ]),
    );
  }
}
