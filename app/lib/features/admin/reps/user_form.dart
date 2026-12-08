import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';

/// Iraqi mobile number, local or international form (server normalises; plan 6).
final _phoneRe = RegExp(r'^(07\d{9}|\+9647\d{9})$');
const _minPassword = 8;

/// All supervisors, for the supervisor dropdown.
final supervisorsProvider = FutureProvider<List<AppUser>>((ref) {
  final api = ref.watch(adminApiProvider);
  return api.all((c) => api.users(cursor: c, role: 'supervisor', limit: 500));
});

/// Create / edit user modal (no Figma frame; built from the Tasks modal components).
/// Resolves true when saved.
class UserFormModal extends ConsumerStatefulWidget {
  const UserFormModal({super.key, this.user});

  final AppUser? user;

  @override
  ConsumerState<UserFormModal> createState() => _UserFormModalState();
}

class _UserFormModalState extends ConsumerState<UserFormModal> {
  final _form = GlobalKey<FormState>();
  late final AppUser? u = widget.user;
  late final _name = TextEditingController(text: u?.fullName ?? '');
  late final _username = TextEditingController(text: u?.username ?? '');
  late final _phone = TextEditingController(text: u?.phone ?? '');
  final _password = TextEditingController();
  late Role _role = u?.role ?? Role.rep;
  late String? _supervisor = u?.supervisorId;
  late final Set<String> _territories = {...?u?.territoryIds};
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_name, _username, _phone, _password]) {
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
    final body = <String, Object?>{
      'username': _username.text.trim(),
      'full_name': _name.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'role': _role.name,
      'supervisor_id': _role == Role.rep ? _supervisor : null,
      'territory_ids': _territories.toList(),
      if (_password.text.isNotEmpty) 'password': _password.text,
    };
    try {
      final api = ref.read(adminApiProvider);
      if (u == null) {
        await api.createUser(body);
      } else {
        await api.updateUser(u!.id, body);
      }
      ref.invalidate(repsProvider);
      ref.invalidate(supervisorsProvider);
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
    final ar = context.isAr;
    final territories = ref.watch(territoriesProvider).value ?? const <Territory>[];
    final supervisors = ref.watch(supervisorsProvider).value ?? const <AppUser>[];
    final isAdmin = ref.watch(sessionProvider).value?.role == Role.admin;
    Widget pair(Widget a, Widget b) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: a),
          const SizedBox(width: BrandTokens.s12),
          Expanded(child: b),
        ]);

    return BrandModal(
      width: 620,
      title: u == null ? l.userFormNew : l.userFormEdit,
      subtitle: l.userFormSubtitle,
      body: Form(
        key: _form,
        child: FormRows(children: [
          pair(
            LabeledField(
              label: l.fieldFullName,
              child: BrandTextField(controller: _name, autofocus: true, validator: (v) => (v ?? '').trim().isEmpty ? l.required : null),
            ),
            LabeledField(
              label: l.username,
              child: BrandTextField(
                controller: _username,
                inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                validator: (v) => (v ?? '').trim().length < 3 ? l.usernameRule : null,
              ),
            ),
          ),
          pair(
            LabeledField(
              label: l.fieldPhone,
              child: BrandTextField(
                controller: _phone,
                hint: '07XXXXXXXXX',
                keyboardType: TextInputType.phone,
                validator: (v) => (v ?? '').trim().isEmpty || _phoneRe.hasMatch(v!.trim()) ? null : l.invalidPhone,
              ),
            ),
            LabeledField(
              label: l.fieldRole,
              child: BrandDropdown<Role>(
                value: _role,
                items: [for (final r in Role.values) DropdownMenuItem(value: r, child: Text(context.roleLabel(r.name)))],
                onChanged: isAdmin ? (v) => setState(() => _role = v ?? _role) : null,
              ),
            ),
          ),
          if (_role == Role.rep)
            LabeledField(
              label: l.fieldSupervisor,
              child: BrandDropdown<String?>(
                value: supervisors.any((s) => s.id == _supervisor) ? _supervisor : null,
                items: [
                  DropdownMenuItem(value: null, child: Text(l.noSupervisor)),
                  for (final s in supervisors) DropdownMenuItem(value: s.id, child: Text(s.fullName)),
                ],
                onChanged: (v) => setState(() => _supervisor = v),
              ),
            ),
          LabeledField(
            label: l.fieldTerritories,
            child: Wrap(spacing: BrandTokens.s8, runSpacing: BrandTokens.s8, children: [
              for (final t in territories)
                BrandChip(
                  label: t.name(ar),
                  selected: _territories.contains(t.id),
                  onTap: () => setState(() => _territories.contains(t.id) ? _territories.remove(t.id) : _territories.add(t.id)),
                ),
            ]),
          ),
          LabeledField(
            label: u == null ? l.fieldPassword : l.fieldNewPassword,
            child: BrandTextField(
              controller: _password,
              obscure: true,
              validator: (v) {
                final s = v ?? '';
                if (u == null && s.isEmpty) return l.required;
                if (s.isNotEmpty && s.length < _minPassword) return l.minChars(context.n(_minPassword));
                return null;
              },
            ),
          ),
          if (_error != null) Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.of(context).pop(false)),
        BrandButton(label: u == null ? l.create : l.save, onPressed: _save, busy: _busy, width: 160),
      ],
    );
  }
}
