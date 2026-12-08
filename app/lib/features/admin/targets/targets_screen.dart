import 'package:flutter/services.dart';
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
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/liquid_progress.dart';
import '../../../widgets/states.dart';

final targetsProvider = FutureProvider.autoDispose<List<TargetProgress>>((ref) => ref.watch(adminApiProvider).targets());

/// Targets (plan 10.6; no Figma frame — table + liquid progress from the Rep profile frame).
class TargetsScreen extends ConsumerStatefulWidget {
  const TargetsScreen({super.key});

  @override
  ConsumerState<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends ConsumerState<TargetsScreen> {
  String? _metric;
  String? _period;
  String? _rep;

  Future<void> _edit([TargetProgress? t]) async {
    if (await BrandModal.show<bool>(context, TargetFormModal(target: t)) == true) ref.invalidate(targetsProvider);
  }

  Future<void> _delete(TargetProgress t) async {
    if (!await confirmDialog(context, context.l.deleteTargetConfirm, action: context.l.delete, danger: true)) return;
    try {
      await ref.read(adminApiProvider).deleteTarget(t.id);
      ref.invalidate(targetsProvider);
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final data = ref.watch(targetsProvider);
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    final rows = (data.value ?? const <TargetProgress>[])
        .where((t) => (_metric == null || t.metric == _metric) && (_period == null || t.period == _period) && (_rep == null || t.userId == _rep))
        .toList()
      ..sort((a, b) => a.userName.compareTo(b.userName));
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navTargets, subtitle: l.targetsSubtitle, actions: [BrandButton(label: l.setTarget, onPressed: _edit)]),
        const SizedBox(height: BrandTokens.sectionGap),
        Row(children: [
          FilterDropdownChip<String>(
            label: l.allReps,
            allLabel: l.allReps,
            value: _rep,
            options: [for (final r in reps) (r.id, r.fullName)],
            onSelected: (v) => setState(() => _rep = v),
          ),
          const SizedBox(width: BrandTokens.s10),
          FilterDropdownChip<String>(
            label: l.allMetrics,
            allLabel: l.allMetrics,
            value: _metric,
            options: [for (final m in const ['visits', 'new_stores']) (m, context.metricLabel(m))],
            onSelected: (v) => setState(() => _metric = v),
          ),
          const SizedBox(width: BrandTokens.s10),
          FilterDropdownChip<String>(
            label: l.colPeriod,
            allLabel: l.all,
            value: _period,
            options: [for (final p in const ['daily', 'weekly', 'monthly']) (p, context.periodLabel(p))],
            onSelected: (v) => setState(() => _period = v),
          ),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: BrandCard(
            padding: const EdgeInsets.all(BrandTokens.s12),
            child: switch (data) {
              AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(targetsProvider)),
              AsyncData() => BrandTable<TargetProgress>(
                  rows: rows,
                  rowKey: (t) => t.id,
                  onRowTap: _edit,
                  empty: EmptyView(text: l.noTargets),
                  columns: [
                    BrandColumn(label: l.colRep, flex: 3, cell: (t) => cellText(t.userName, strong: true)),
                    BrandColumn(label: l.colMetric, flex: 2, cell: (t) => cellText(context.metricLabel(t.metric))),
                    BrandColumn(label: l.colPeriod, flex: 2, cell: (t) => cellText(context.periodLabel(t.period))),
                    BrandColumn(
                      label: l.fieldStartsOn,
                      flex: 3,
                      cell: (t) => cellText(
                        l.periodRange(
                          t.periodStart == null ? l.none : context.dateShort(t.periodStart!),
                          t.periodEnd == null ? l.openEnded : context.dateShort(t.periodEnd!),
                        ),
                        color: BrandTokens.mute,
                      ),
                    ),
                    BrandColumn(label: l.colTarget, flex: 1, cell: (t) => cellText(context.n(t.targetValue))),
                    BrandColumn(label: l.colAchieved, flex: 1, cell: (t) => cellText(context.n(t.achieved), color: BrandTokens.yellow, strong: true)),
                    BrandColumn(
                      label: l.colProgress,
                      flex: 4,
                      cell: (t) => Row(children: [
                        Expanded(child: LiquidProgress(value: t.pct / 100)),
                        SizedBox(
                          width: 56,
                          child: Text(l.pctValue(context.pct(t.pct)), textAlign: TextAlign.end, style: BrandText.cellStrong(t.pct >= 100 ? BrandTokens.success : BrandTokens.white)),
                        ),
                      ]),
                    ),
                    BrandColumn(
                      label: '',
                      width: 44,
                      cell: (t) => BrandIconButton(icon: Icons.delete_outline, tooltip: l.delete, color: BrandTokens.danger, onPressed: () => _delete(t)),
                    ),
                  ],
                ),
              _ => const LoadingView(),
            },
          ),
        ),
      ]),
    );
  }
}

/// Create (for many reps at once) or edit a target. Resolves true when saved.
class TargetFormModal extends ConsumerStatefulWidget {
  const TargetFormModal({super.key, this.target});

  final TargetProgress? target;

  @override
  ConsumerState<TargetFormModal> createState() => _TargetFormModalState();
}

class _TargetFormModalState extends ConsumerState<TargetFormModal> {
  final _form = GlobalKey<FormState>();
  late final TargetProgress? t = widget.target;
  late final _value = TextEditingController(text: t == null ? '' : '${t!.targetValue}');
  late String _metric = t?.metric ?? 'visits';
  late String _period = t?.period ?? 'monthly';
  late DateTime? _starts = t?.startsOn == null ? DateTime.now() : DateTime.tryParse(t!.startsOn!);
  late DateTime? _ends = t?.endsOn == null ? null : DateTime.tryParse(t!.endsOn!);
  late final Set<String> _reps = {if (t != null) t!.userId};
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = _form.currentState!.validate();
    if (_reps.isEmpty) setState(() => _error = context.l.pickRepsFirst);
    if (!ok || _reps.isEmpty || _starts == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final body = {
      'metric': _metric,
      'period': _period,
      'target_value': int.parse(_value.text.trim()),
      'starts_on': ymd(_starts!),
      'ends_on': _ends == null ? null : ymd(_ends!),
    };
    try {
      final api = ref.read(adminApiProvider);
      if (t == null) {
        await api.createTargets({...body, 'user_ids': _reps.toList()});
      } else {
        await api.updateTarget(t!.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    return BrandModal(
      title: t == null ? l.targetFormTitle : l.targetFormEdit,
      subtitle: l.targetFormSubtitle,
      body: Form(
        key: _form,
        child: FormRows(children: [
          LabeledField(
            label: l.fieldAssignees,
            child: t != null
                ? Text(t!.userName, style: BrandText.bodyStrong())
                : Wrap(spacing: BrandTokens.s8, runSpacing: BrandTokens.s8, children: [
                    for (final r in reps.where((r) => r.isActive))
                      BrandChip(
                        label: r.fullName,
                        selected: _reps.contains(r.id),
                        onTap: () => setState(() => _reps.contains(r.id) ? _reps.remove(r.id) : _reps.add(r.id)),
                      ),
                  ]),
          ),
          LabeledField(
            label: l.fieldMetric,
            child: ChipToggle<String>(
              value: _metric,
              options: [for (final m in const ['visits', 'new_stores']) (m, context.metricLabel(m))],
              onChanged: (v) => setState(() => _metric = v),
            ),
          ),
          LabeledField(
            label: l.fieldPeriod,
            child: ChipToggle<String>(
              value: _period,
              options: [for (final p in const ['daily', 'weekly', 'monthly']) (p, context.periodLabel(p))],
              onChanged: (v) => setState(() => _period = v),
            ),
          ),
          LabeledField(
            label: l.fieldTargetValue,
            child: BrandTextField(
              controller: _value,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) < 1 ? l.invalidNumber : null,
            ),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: LabeledField(
                label: l.fieldStartsOn,
                child: DateField(value: _starts, allowClear: false, onChanged: (d) => setState(() => _starts = d), format: context.date),
              ),
            ),
            const SizedBox(width: BrandTokens.s10),
            Expanded(
              child: LabeledField(
                label: l.fieldEndsOn,
                child: DateField(value: _ends, hint: l.openEnded, onChanged: (d) => setState(() => _ends = d), format: context.date),
              ),
            ),
          ]),
          if (_error != null) Text(_error is String ? _error! as String : context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.of(context).pop(false)),
        BrandButton(label: l.save, onPressed: _save, busy: _busy, width: 160),
      ],
    );
  }
}
