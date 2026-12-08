import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/admin_api.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';
import '../../../widgets/states.dart';

Color priorityColor(String p) => switch (p) { 'high' => BrandTokens.danger, 'normal' => BrandTokens.yellow, _ => BrandTokens.mute };

/// Figma "Modal / New task" (500 wide): title, assigned reps, due date + priority, linked store,
/// description. Assigning several reps creates one task each (plan 7.5). Resolves true when created.
class NewTaskModal extends ConsumerStatefulWidget {
  const NewTaskModal({super.key, this.repIds = const []});

  final List<String> repIds;

  @override
  ConsumerState<NewTaskModal> createState() => _NewTaskModalState();
}

class _NewTaskModalState extends ConsumerState<NewTaskModal> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  late final Set<String> _reps = {...widget.repIds};
  String _type = 'visit_store';
  String _priority = 'normal';
  DateTime? _due = DateTime.now();
  StoreRow? _store;
  String? _territory;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = _form.currentState!.validate();
    if (_reps.isEmpty) setState(() => _error = context.l.pickRepsFirst);
    if (!ok || _reps.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminApiProvider).createTasks({
        'assigned_to': _reps.toList(),
        'type': _type,
        'title': _title.text.trim(),
        'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
        'priority': _priority,
        'due_date': _due == null ? null : ymd(_due!),
        'store_id': _store?.id,
        'territory_id': _territory ?? _store?.territoryId,
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickReps(List<AppUser> reps) async {
    final picked = await showDialog<Set<String>>(context: context, barrierColor: BrandTokens.scrim, builder: (_) => _RepPicker(reps: reps, initial: _reps));
    if (picked != null) {
      setState(() => _reps
        ..clear()
        ..addAll(picked));
    }
  }

  Future<void> _pickStore() async {
    final s = await showDialog<StoreRow>(context: context, barrierColor: BrandTokens.scrim, builder: (_) => const StorePickerDialog());
    if (s != null) setState(() => _store = s);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final repNames = reps.where((r) => _reps.contains(r.id)).map((r) => r.fullName).toList();
    Widget fieldBox(String text, {Color color = BrandTokens.white, VoidCallback? onTap, Widget? trailing}) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BrandTokens.radiusField),
          child: Container(
            height: BrandTokens.controlHeight,
            padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
            decoration: BoxDecoration(color: BrandTokens.ink3, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
            child: Row(children: [
              Expanded(child: Text(text, style: BrandText.body(color), maxLines: 1, overflow: TextOverflow.ellipsis)),
              trailing ?? const Icon(Icons.expand_more, size: 18, color: BrandTokens.mute),
            ]),
          ),
        );

    return BrandModal(
      title: l.newTaskTitle,
      subtitle: l.newTaskSubtitle,
      body: Form(
        key: _form,
        child: FormRows(children: [
          LabeledField(
            label: l.fieldTaskTitle,
            child: BrandTextField(controller: _title, autofocus: true, validator: (v) => (v ?? '').trim().isEmpty ? l.required : null),
          ),
          LabeledField(
            label: l.fieldAssignees,
            child: fieldBox(
              repNames.isEmpty ? l.pickReps : (repNames.length <= 2 ? repNames.join('، ') : l.assigneesCount(context.n(repNames.length))),
              color: repNames.isEmpty ? BrandTokens.mute : BrandTokens.white,
              onTap: () => _pickReps(reps),
            ),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: LabeledField(
                label: l.fieldDueDate,
                child: DateField(value: _due, onChanged: (d) => setState(() => _due = d), format: context.date, hint: l.noDue),
              ),
            ),
            const SizedBox(width: BrandTokens.s10),
            Expanded(
              child: LabeledField(
                label: l.fieldPriority,
                child: BrandDropdown<String>(
                  value: _priority,
                  items: [
                    for (final p in const ['high', 'normal', 'low'])
                      DropdownMenuItem(value: p, child: Text('${context.priorityLabel(p)}  ●', style: BrandText.body(priorityColor(p)))),
                  ],
                  onChanged: (v) => setState(() => _priority = v ?? _priority),
                ),
              ),
            ),
          ]),
          LabeledField(
            label: l.fieldType,
            child: ChipToggle<String>(
              value: _type,
              options: [for (final t in const ['visit_store', 'update_store', 'cover_territory']) (t, context.taskTypeLabel(t))],
              onChanged: (v) => setState(() => _type = v),
            ),
          ),
          if (_type == 'cover_territory')
            LabeledField(
              label: l.fieldLinkedTerritory,
              child: BrandDropdown<String?>(
                value: _territory,
                items: [
                  DropdownMenuItem(value: null, child: Text(l.noTerritoryLinked)),
                  for (final t in territories) DropdownMenuItem(value: t.id, child: Text(t.name(ar))),
                ],
                onChanged: (v) => setState(() => _territory = v),
              ),
            )
          else
            LabeledField(
              label: l.fieldLinkedStore,
              child: fieldBox(
                _store == null ? l.pickStore : '${_store!.name} · ${_store!.territory(ar)}',
                color: _store == null ? BrandTokens.mute : BrandTokens.white,
                onTap: _pickStore,
                trailing: _store == null
                    ? null
                    : InkWell(onTap: () => setState(() => _store = null), child: const Icon(Icons.close, size: 16, color: BrandTokens.mute)),
              ),
            ),
          LabeledField(label: l.fieldDescription, child: BrandTextField(controller: _description, maxLines: 3)),
          if (_error != null)
            Text(_error is String ? _error! as String : context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, width: 130, onPressed: () => Navigator.of(context).pop(false)),
        BrandButton(label: l.createTask, width: 145, onPressed: _submit, busy: _busy),
      ],
    );
  }
}

class _RepPicker extends StatefulWidget {
  const _RepPicker({required this.reps, required this.initial});

  final List<AppUser> reps;
  final Set<String> initial;

  @override
  State<_RepPicker> createState() => _RepPickerState();
}

class _RepPickerState extends State<_RepPicker> {
  late final Set<String> _sel = {...widget.initial};
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final shown = widget.reps.where((r) => r.isActive && (_q.isEmpty || r.fullName.contains(_q) || r.username.contains(_q))).toList();
    return BrandModal(
      width: 420,
      title: l.pickReps,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SearchInput(hint: l.repSearchHint, onChanged: (v) => setState(() => _q = v.trim())),
        CheckboxListTile(
          value: shown.isNotEmpty && shown.every((r) => _sel.contains(r.id)),
          title: Text(l.selectAll, style: BrandText.bodyStrong()),
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (v) => setState(() => v == true ? _sel.addAll(shown.map((r) => r.id)) : _sel.removeAll(shown.map((r) => r.id))),
        ),
        const Divider(color: BrandTokens.ink3, height: 1),
        for (final r in shown)
          CheckboxListTile(
            dense: true,
            value: _sel.contains(r.id),
            title: Text(r.fullName, style: BrandText.body()),
            subtitle: Text(r.username, style: BrandText.caption()),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() => v == true ? _sel.add(r.id) : _sel.remove(r.id)),
          ),
      ]),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.pop(context)),
        BrandButton(label: l.assigneesCount(context.n(_sel.length)), onPressed: () => Navigator.pop(context, _sel)),
      ],
    );
  }
}

/// Searchable store picker (server-side search over the full registry).
class StorePickerDialog extends ConsumerStatefulWidget {
  const StorePickerDialog({super.key});

  @override
  ConsumerState<StorePickerDialog> createState() => _StorePickerDialogState();
}

class _StorePickerDialogState extends ConsumerState<StorePickerDialog> {
  List<StoreRow>? _rows;
  Object? _error;
  Timer? _debounce;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final g = ++_gen;
    try {
      final p = await ref.read(adminApiProvider).stores(StoreFilter(q: q), sort: 'name', asc: true, limit: 50);
      if (mounted && g == _gen) setState(() => _rows = p.items);
    } catch (e) {
      if (mounted && g == _gen) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    return BrandModal(
      width: 480,
      title: l.pickStore,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SearchInput(
          hint: l.storeSearchHint,
          onChanged: (v) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 350), () => _search(v.trim()));
          },
        ),
        const SizedBox(height: BrandTokens.s8),
        if (_error != null)
          ErrorView(error: _error!)
        else if (_rows == null)
          const SizedBox(height: 120, child: LoadingView())
        else if (_rows!.isEmpty)
          SizedBox(height: 120, child: EmptyView(text: l.noResults))
        else
          for (final s in _rows!)
            ListTile(
              dense: true,
              title: Text(s.name, style: BrandText.body()),
              subtitle: Text('${s.territory(ar)} · ${s.repName}', style: BrandText.caption()),
              onTap: () => Navigator.pop(context, s),
            ),
      ]),
      actions: [BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.pop(context))],
    );
  }
}
