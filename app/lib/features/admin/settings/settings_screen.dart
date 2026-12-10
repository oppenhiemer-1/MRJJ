import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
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
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';

enum _Tab { territories, lookups, versions, thresholds }

final _versionRe = RegExp(r'^\d+\.\d+\.\d+$');

/// Settings (plan 10.8; no Figma frame — built from the registry, chip and modal components).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _Tab _tab = _Tab.territories;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final admin = ref.watch(sessionProvider).value?.role == Role.admin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navSettings, subtitle: l.settingsSubtitle, actions: [
          // A developer tool: only in debug builds (the route stays for design/capture.ps1).
          if (kDebugMode)
            BrandButton.secondary(label: l.componentGallery, icon: Icons.widgets_outlined, onPressed: () => context.go(Routes.gallery)),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        ChipToggle<_Tab>(
          value: _tab,
          options: [
            (_Tab.territories, l.tabTerritories),
            (_Tab.lookups, l.tabLookups),
            (_Tab.versions, l.tabVersions),
            (_Tab.thresholds, l.tabThresholds),
          ],
          onChanged: (t) => setState(() => _tab = t),
        ),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: switch (_tab) {
            _Tab.territories => _Territories(admin: admin),
            _Tab.lookups => _Lookups(admin: admin),
            _Tab.versions => _Versions(admin: admin),
            _Tab.thresholds => _Thresholds(admin: admin),
          },
        ),
      ]),
    );
  }
}

// ------------------------------------------------------------------ territories

class _Territories extends ConsumerWidget {
  const _Territories({required this.admin});

  final bool admin;

  Future<void> _edit(BuildContext context, WidgetRef ref, [Territory? t]) async {
    if (await BrandModal.show<bool>(context, _TerritoryForm(t: t)) == true) ref.invalidate(territoriesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final data = ref.watch(territoriesProvider);
    return BrandCard(
      padding: const EdgeInsets.all(BrandTokens.s12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (admin)
          Align(alignment: AlignmentDirectional.centerEnd, child: BrandButton(label: l.addTerritory, onPressed: () => _edit(context, ref))),
        const SizedBox(height: BrandTokens.s12),
        Expanded(
          child: switch (data) {
            AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(territoriesProvider)),
            AsyncData(:final value) => BrandTable<Territory>(
                rows: value,
                rowKey: (t) => t.id,
                onRowTap: admin ? (t) => _edit(context, ref, t) : null,
                empty: EmptyView(text: l.noResults),
                columns: [
                  BrandColumn(label: l.fieldNameAr, flex: 3, cell: (t) => cellText(t.nameAr, strong: true)),
                  BrandColumn(label: l.fieldNameEn, flex: 3, cell: (t) => cellText(t.nameEn ?? l.none, color: BrandTokens.mute)),
                  BrandColumn(label: l.colGovernorate, flex: 2, cell: (t) => cellText(t.governorate)),
                  BrandColumn(label: l.colStores, flex: 1, cell: (t) => cellText(context.n(t.storeCount))),
                  BrandColumn(label: l.colReps, flex: 1, cell: (t) => cellText(context.n(t.repCount))),
                  if (admin)
                    BrandColumn(
                      label: '',
                      width: 44,
                      cell: (t) => BrandIconButton(
                        icon: Icons.delete_outline,
                        tooltip: l.delete,
                        color: BrandTokens.danger,
                        onPressed: () async {
                          if (!await confirmDialog(context, l.deleteTerritoryConfirm, action: l.delete, danger: true)) return;
                          try {
                            await ref.read(adminApiProvider).deleteTerritory(t.id);
                            ref.invalidate(territoriesProvider);
                          } catch (e) {
                            if (context.mounted) toast(context, context.errorText(e), error: true);
                          }
                        },
                      ),
                    ),
                ],
              ),
            _ => const LoadingView(),
          },
        ),
      ]),
    );
  }
}

class _TerritoryForm extends ConsumerStatefulWidget {
  const _TerritoryForm({this.t});

  final Territory? t;

  @override
  ConsumerState<_TerritoryForm> createState() => _TerritoryFormState();
}

class _TerritoryFormState extends ConsumerState<_TerritoryForm> {
  final _form = GlobalKey<FormState>();
  late final _ar = TextEditingController(text: widget.t?.nameAr ?? '');
  late final _en = TextEditingController(text: widget.t?.nameEn ?? '');
  late final _gov = TextEditingController(text: widget.t?.governorate ?? '');
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _ar.dispose();
    _en.dispose();
    _gov.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final body = {'name_ar': _ar.text.trim(), 'name_en': _en.text.trim().isEmpty ? null : _en.text.trim(), 'governorate': _gov.text.trim()};
    try {
      final api = ref.read(adminApiProvider);
      widget.t == null ? await api.createTerritory(body) : await api.updateTerritory(widget.t!.id, body);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String? req(String? v) => (v ?? '').trim().isEmpty ? l.required : null;
    return BrandModal(
      title: l.territoryForm,
      body: Form(
        key: _form,
        child: FormRows(children: [
          LabeledField(label: l.fieldNameAr, child: BrandTextField(controller: _ar, autofocus: true, validator: req)),
          LabeledField(label: l.fieldNameEn, child: BrandTextField(controller: _en)),
          LabeledField(label: l.fieldGovernorate, child: BrandTextField(controller: _gov, validator: req)),
          if (_error != null) Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.pop(context, false)),
        BrandButton(label: l.save, onPressed: _save, busy: _busy, width: 145),
      ],
    );
  }
}

// ------------------------------------------------------------------ lookups

class _Lookups extends ConsumerStatefulWidget {
  const _Lookups({required this.admin});

  final bool admin;

  @override
  ConsumerState<_Lookups> createState() => _LookupsState();
}

class _LookupsState extends ConsumerState<_Lookups> {
  String _kind = 'store_size';

  Future<void> _edit([LookupOption? o]) async {
    if (await BrandModal.show<bool>(context, _LookupForm(kind: _kind, o: o)) == true) ref.invalidate(lookupsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final data = ref.watch(lookupsProvider);
    return BrandCard(
      padding: const EdgeInsets.all(BrandTokens.s12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ChipToggle<String>(
            value: _kind,
            options: [('store_size', l.kindStoreSize), ('store_category', l.kindStoreCategory), ('contact_role', l.kindContactRole)],
            onChanged: (k) => setState(() => _kind = k),
          ),
          const Spacer(),
          if (widget.admin) BrandButton(label: l.addOption, onPressed: _edit),
        ]),
        const SizedBox(height: BrandTokens.s12),
        Expanded(
          child: switch (data) {
            AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(lookupsProvider)),
            AsyncData(:final value) => BrandTable<LookupOption>(
                rows: value.ofKind(_kind),
                rowKey: (o) => o.id,
                onRowTap: widget.admin ? _edit : null,
                empty: EmptyView(text: l.noResults),
                columns: [
                  BrandColumn(label: l.fieldOrder, width: 70, cell: (o) => cellText(context.n(o.sortOrder), color: BrandTokens.mute)),
                  BrandColumn(label: l.fieldCode, flex: 2, cell: (o) => cellText(o.code, color: BrandTokens.mute)),
                  BrandColumn(label: l.fieldLabelAr, flex: 2, cell: (o) => cellText(o.labelAr, strong: true)),
                  BrandColumn(label: l.fieldLabelEn, flex: 2, cell: (o) => cellText(o.labelEn)),
                  BrandColumn(label: l.fieldHintAr, flex: 3, cell: (o) => cellText((ar ? o.hintAr : o.hintEn) ?? l.none, color: BrandTokens.mute)),
                  BrandColumn(
                    label: l.fieldActive,
                    width: 110,
                    cell: (o) => StatusPill(label: o.isActive ? l.active : l.inactive, color: o.isActive ? BrandTokens.success : BrandTokens.mute, width: 90),
                  ),
                ],
              ),
            _ => const LoadingView(),
          },
        ),
      ]),
    );
  }
}

class _LookupForm extends ConsumerStatefulWidget {
  const _LookupForm({required this.kind, this.o});

  final String kind;
  final LookupOption? o;

  @override
  ConsumerState<_LookupForm> createState() => _LookupFormState();
}

class _LookupFormState extends ConsumerState<_LookupForm> {
  final _form = GlobalKey<FormState>();
  late final LookupOption? o = widget.o;
  late final _code = TextEditingController(text: o?.code ?? '');
  late final _ar = TextEditingController(text: o?.labelAr ?? '');
  late final _en = TextEditingController(text: o?.labelEn ?? '');
  late final _hintAr = TextEditingController(text: o?.hintAr ?? '');
  late final _hintEn = TextEditingController(text: o?.hintEn ?? '');
  late final _order = TextEditingController(text: '${o?.sortOrder ?? 0}');
  late bool _active = o?.isActive ?? true;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_code, _ar, _en, _hintAr, _hintEn, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final body = {
      'label_ar': _ar.text.trim(),
      'label_en': _en.text.trim(),
      'hint_ar': opt(_hintAr),
      'hint_en': opt(_hintEn),
      'sort_order': int.parse(_order.text.trim()),
      'is_active': _active,
    };
    try {
      final api = ref.read(adminApiProvider);
      o == null ? await api.createLookup({...body, 'kind': widget.kind, 'code': _code.text.trim()}) : await api.updateLookup(o!.id, body);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String? req(String? v) => (v ?? '').trim().isEmpty ? l.required : null;
    Widget pair(Widget a, Widget b) =>
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: BrandTokens.s12), Expanded(child: b)]);
    return BrandModal(
      title: l.lookupForm,
      body: Form(
        key: _form,
        child: FormRows(children: [
          pair(
            LabeledField(
              label: l.fieldCode,
              child: BrandTextField(
                controller: _code,
                enabled: o == null,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-z0-9_]'))],
                validator: req,
              ),
            ),
            LabeledField(
              label: l.fieldOrder,
              child: BrandTextField(
                controller: _order,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => int.tryParse((v ?? '').trim()) == null ? l.invalidNumber : null,
              ),
            ),
          ),
          pair(
            LabeledField(label: l.fieldLabelAr, child: BrandTextField(controller: _ar, validator: req)),
            LabeledField(label: l.fieldLabelEn, child: BrandTextField(controller: _en, validator: req)),
          ),
          pair(
            LabeledField(label: l.fieldHintAr, child: BrandTextField(controller: _hintAr)),
            LabeledField(label: l.fieldHintEn, child: BrandTextField(controller: _hintEn)),
          ),
          Row(children: [
            Checkbox(value: _active, onChanged: (v) => setState(() => _active = v ?? true)),
            Text(l.fieldActive, style: BrandText.cell()),
          ]),
          if (_error != null) Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
        ]),
      ),
      actions: [
        BrandButton.secondary(label: l.cancel, onPressed: () => Navigator.pop(context, false)),
        BrandButton(label: l.save, onPressed: _save, busy: _busy, width: 145),
      ],
    );
  }
}

// ------------------------------------------------------------------ versions

final _versionsProvider = FutureProvider.autoDispose<List<AppVersionInfo>>((ref) async {
  final api = ref.watch(adminApiProvider);
  return Future.wait([api.appVersion('windows'), api.appVersion('android'), api.appVersion('ios')]);
});

class _Versions extends ConsumerWidget {
  const _Versions({required this.admin});

  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_versionsProvider);
    return switch (data) {
      AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(_versionsProvider)),
      AsyncData(:final value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < value.length; i++) ...[
            if (i > 0) const SizedBox(width: BrandTokens.cardGap),
            Expanded(child: _VersionCard(v: value[i], admin: admin, onSaved: () => ref.invalidate(_versionsProvider))),
          ],
        ]),
      _ => const LoadingView(),
    };
  }
}

class _VersionCard extends ConsumerStatefulWidget {
  const _VersionCard({required this.v, required this.admin, required this.onSaved});

  final AppVersionInfo v;
  final bool admin;
  final VoidCallback onSaved;

  @override
  ConsumerState<_VersionCard> createState() => _VersionCardState();
}

class _VersionCardState extends ConsumerState<_VersionCard> {
  final _form = GlobalKey<FormState>();
  late final _latest = TextEditingController(text: widget.v.latest);
  late final _min = TextEditingController(text: widget.v.minSupported);
  late final _url = TextEditingController(text: widget.v.downloadUrl ?? '');
  late final _notes = TextEditingController(text: widget.v.notes ?? '');
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_latest, _min, _url, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(adminApiProvider).setAppVersion(widget.v.platform, {
        'latest': _latest.text.trim(),
        'min_supported': _min.text.trim(),
        'download_url': _url.text.trim().isEmpty ? null : _url.text.trim(),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      });
      if (mounted) toast(context, context.l.saved);
      widget.onSaved();
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String? ver(String? v) => _versionRe.hasMatch((v ?? '').trim()) ? null : l.invalidVersion;
    return BrandCard(
      child: Form(
        key: _form,
        child: FormRows(children: [
          CardHeading(title: switch (widget.v.platform) { 'ios' => l.platformIos, 'android' => l.platformAndroid, _ => l.platformWindows }),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: LabeledField(label: l.fieldLatest, child: BrandTextField(controller: _latest, enabled: widget.admin, validator: ver))),
            const SizedBox(width: BrandTokens.s12),
            Expanded(child: LabeledField(label: l.fieldMinSupported, child: BrandTextField(controller: _min, enabled: widget.admin, validator: ver))),
          ]),
          LabeledField(
            label: l.fieldDownloadUrl,
            child: BrandTextField(
              controller: _url,
              enabled: widget.admin,
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return null;
                final u = Uri.tryParse(s);
                return u != null && (u.scheme == 'https' || u.scheme == 'http') && u.host.isNotEmpty ? null : l.invalidUrl;
              },
            ),
          ),
          LabeledField(label: l.fieldVersionNotes, child: BrandTextField(controller: _notes, enabled: widget.admin, maxLines: 3)),
          if (widget.admin) Align(alignment: AlignmentDirectional.centerEnd, child: BrandButton(label: l.save, onPressed: _save, busy: _busy, width: 145)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ thresholds

/// Setting key -> (label, unit) in display order.
List<(String, String, String)> _thresholds(L10n l) => [
      ('store_gps_accuracy_m', l.thrStoreGps, l.unitMeters),
      ('duplicate_radius_m', l.thrDupRadius, l.unitMeters),
      ('duplicate_name_similarity', l.thrDupSimilarity, l.unitRatio),
      ('checkin_radius_m', l.thrCheckin, l.unitMeters),
      ('pin_max_move_m', l.thrPinMove, l.unitMeters),
      ('visit_auto_close_hours', l.thrAutoClose, l.unitHours),
      ('signal_lost_minutes', l.thrSignalLost, l.unitMinutes),
      ('tracking_min_accuracy_m', l.thrTrackingAccuracy, l.unitMeters),
      ('tracking_distance_m', l.thrTrackingDistance, l.unitMeters),
      ('tracking_interval_s', l.thrTrackingInterval, l.unitSeconds),
      ('tracking_heartbeat_minutes', l.thrTrackingHeartbeat, l.unitMinutes),
      ('tracking_keep_days', l.thrTrackingKeepDays, l.unitDays),
      ('stale_store_days', l.thrStaleDays, l.unitDays),
      ('app_lock_minutes', l.thrAppLock, l.unitMinutes),
    ];

class _Thresholds extends ConsumerWidget {
  const _Thresholds({required this.admin});

  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(settingsProvider);
    return switch (data) {
      AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(settingsProvider)),
      AsyncData(:final value) => BrandCard(
          child: ListView(children: [
            for (final (key, label, unit) in _thresholds(context.l))
              _ThresholdRow(key: ValueKey(key), settingKey: key, label: label, unit: unit, value: value[key], admin: admin),
          ]),
        ),
      _ => const LoadingView(),
    };
  }
}

class _ThresholdRow extends ConsumerStatefulWidget {
  const _ThresholdRow({super.key, required this.settingKey, required this.label, required this.unit, required this.value, required this.admin});

  final String settingKey;
  final String label;
  final String unit;
  final num? value;
  final bool admin;

  @override
  ConsumerState<_ThresholdRow> createState() => _ThresholdRowState();
}

class _ThresholdRowState extends ConsumerState<_ThresholdRow> {
  late final _c = TextEditingController(text: widget.value?.toString() ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = num.tryParse(_c.text.trim());
    if (v == null || v < 0) {
      toast(context, context.l.invalidNumber, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(adminApiProvider).setSetting(widget.settingKey, v);
      ref.invalidate(settingsProvider);
      if (mounted) toast(context, context.l.saved);
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        height: 64,
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.ink3))),
        child: Row(children: [
          Expanded(child: Text(widget.label, style: BrandText.bodyStrong())),
          SizedBox(
            width: 140,
            child: BrandTextField(
              controller: _c,
              enabled: widget.admin,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              onSubmitted: (_) => _save(),
            ),
          ),
          SizedBox(width: 56, child: Padding(padding: const EdgeInsetsDirectional.only(start: 10), child: Text(widget.unit, style: BrandText.cell(BrandTokens.mute)))),
          if (widget.admin) BrandButton.secondary(label: context.l.save, onPressed: _save, busy: _busy, width: 96, height: 40),
        ]),
      );
}
