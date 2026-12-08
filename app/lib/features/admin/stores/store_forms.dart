import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';

/// Edit store modal (no Figma frame; built from the modal/field components of the Tasks frame).
/// Resolves true when saved.
class StoreEditModal extends ConsumerStatefulWidget {
  const StoreEditModal({super.key, required this.store});

  final StoreDetail store;

  @override
  ConsumerState<StoreEditModal> createState() => _StoreEditModalState();
}

class _StoreEditModalState extends ConsumerState<StoreEditModal> {
  final _form = GlobalKey<FormState>();
  late final StoreRow r = widget.store.row;
  late final _name = TextEditingController(text: r.name);
  late final _address = TextEditingController(text: r.address ?? '');
  late final _notes = TextEditingController(text: widget.store.notes ?? '');
  late final _lat = TextEditingController(text: r.lat.toStringAsFixed(6));
  late final _lng = TextEditingController(text: r.lng.toStringAsFixed(6));
  late String _size = r.sizeCode;
  late String _category = r.categoryCode;
  late String _territory = r.territoryId;
  late String _rep = r.repId;
  late int? _rating = r.rating;
  late bool _benchmark = r.isBenchmark;
  late bool _warehouse = r.hasWarehouse;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_name, _address, _notes, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final lat = double.parse(_lat.text.trim());
    final lng = double.parse(_lng.text.trim());
    final body = <String, Object?>{
      if (_name.text.trim() != r.name) 'name': _name.text.trim(),
      if (_address.text.trim() != (r.address ?? '')) 'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
      if (_notes.text.trim() != (widget.store.notes ?? '')) 'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      if (_size != r.sizeCode) 'size_code': _size,
      if (_category != r.categoryCode) 'category_code': _category,
      if (_territory != r.territoryId) 'territory_id': _territory,
      if (_rep != r.repId) 'owner_rep_id': _rep,
      if (_rating != r.rating) 'business_rating': _rating,
      if (_benchmark != r.isBenchmark) 'is_benchmark': _benchmark,
      if (_warehouse != r.hasWarehouse) 'has_warehouse': _warehouse,
      if ((lat - r.lat).abs() > 1e-7 || (lng - r.lng).abs() > 1e-7) 'location': {'lat': lat, 'lng': lng},
    };
    try {
      if (body.isNotEmpty) await ref.read(adminApiProvider).updateStore(r.id, body);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _coord(String? v, double min, double max) {
    final d = double.tryParse((v ?? '').trim());
    return d == null || d < min || d > max ? context.l.invalidNumber : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final reps = ref.watch(repsProvider).value ?? const <AppUser>[];
    List<DropdownMenuItem<String>> opts(String kind) =>
        [for (final o in lookups.ofKind(kind)) DropdownMenuItem(value: o.code, child: Text(o.label(ar)))];
    Widget pair(Widget a, Widget b) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: a),
          const SizedBox(width: BrandTokens.s12),
          Expanded(child: b),
        ]);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.]'))];

    return BrandModal(
      width: 620,
      title: l.editStore,
      subtitle: l.editStoreSubtitle,
      body: Form(
        key: _form,
        child: FormRows(children: [
          LabeledField(
            label: l.fieldName,
            child: BrandTextField(controller: _name, validator: (v) => (v ?? '').trim().isEmpty ? l.required : null),
          ),
          LabeledField(label: l.fieldAddress, child: BrandTextField(controller: _address)),
          pair(
            LabeledField(label: l.fieldSize, child: BrandDropdown<String>(value: _size, items: opts('store_size'), onChanged: (v) => setState(() => _size = v ?? _size))),
            LabeledField(
              label: l.fieldCategory,
              child: BrandDropdown<String>(value: _category, items: opts('store_category'), onChanged: (v) => setState(() => _category = v ?? _category)),
            ),
          ),
          pair(
            LabeledField(
              label: l.fieldTerritory,
              child: BrandDropdown<String>(
                value: _territory,
                items: [for (final t in territories) DropdownMenuItem(value: t.id, child: Text(t.name(ar)))],
                onChanged: (v) => setState(() => _territory = v ?? _territory),
              ),
            ),
            LabeledField(
              label: l.fieldRep,
              child: BrandDropdown<String>(
                value: reps.any((u) => u.id == _rep) ? _rep : null,
                items: [for (final u in reps) DropdownMenuItem(value: u.id, child: Text(u.fullName))],
                onChanged: (v) => setState(() => _rep = v ?? _rep),
              ),
            ),
          ),
          pair(
            LabeledField(
              label: l.fieldRating,
              child: BrandDropdown<int?>(
                value: _rating,
                items: [
                  DropdownMenuItem(value: null, child: Text(l.none)),
                  for (var i = 1; i <= 5; i++) DropdownMenuItem(value: i, child: Text(context.n(i))),
                ],
                onChanged: (v) => setState(() => _rating = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(children: [
                _Check(label: l.fieldBenchmark, value: _benchmark, onChanged: (v) => setState(() => _benchmark = v)),
                _Check(label: l.fieldWarehouse, value: _warehouse, onChanged: (v) => setState(() => _warehouse = v)),
              ]),
            ),
          ),
          pair(
            LabeledField(label: l.fieldLat, child: BrandTextField(controller: _lat, inputFormatters: decimal, validator: (v) => _coord(v, -90, 90))),
            LabeledField(label: l.fieldLng, child: BrandTextField(controller: _lng, inputFormatters: decimal, validator: (v) => _coord(v, -180, 180))),
          ),
          LabeledField(label: l.fieldNotes, child: BrandTextField(controller: _notes, maxLines: 3)),
          if (_error != null) Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.of(context).pop(false)),
        BrandButton(label: l.save, onPressed: _save, busy: _busy, width: 160),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => onChanged(!value),
        child: SizedBox(
          height: 32,
          child: Row(children: [
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
            Text(label, style: BrandText.cell()),
          ]),
        ),
      );
}

/// Reject modal: the note is required and shown to the rep (plan 10.2).
class RejectModal extends ConsumerStatefulWidget {
  const RejectModal({super.key, required this.storeId});

  final String storeId;

  @override
  ConsumerState<RejectModal> createState() => _RejectModalState();
}

class _RejectModalState extends ConsumerState<RejectModal> {
  final _note = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(adminApiProvider).reject(widget.storeId, _note.text.trim());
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
    return BrandModal(
      title: l.rejectTitle,
      subtitle: l.rejectSubtitle,
      body: Form(
        key: _form,
        child: FormRows(children: [
          LabeledField(
            label: l.rejectNote,
            child: BrandTextField(controller: _note, maxLines: 4, autofocus: true, validator: (v) => (v ?? '').trim().isEmpty ? l.required : null),
          ),
          if (_error != null) Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.of(context).pop(false)),
        BrandButton(label: l.rejectStore, kind: BrandButtonKind.danger, onPressed: _submit, busy: _busy, width: 160),
      ],
    );
  }
}
