import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/env.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/phone.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/local/local_db.dart';
import '../../../data/local/rep_repository.dart';
import '../rep_providers.dart';
import '../rep_routes.dart';
import '../services/device_services.dart';
import '../store_detail_screen.dart' show locationErrorText;
import '../visit_screen.dart' show DashedBorderPainter;
import '../widgets/rep_photo.dart';
import '../widgets/rep_ui.dart';
import 'store_draft.dart';

/// Stitch screens 5-8: location, photos, contact, classification (plan 10.4 and 13).
class AddStoreScreen extends ConsumerStatefulWidget {
  const AddStoreScreen({super.key});

  @override
  ConsumerState<AddStoreScreen> createState() => _AddStoreScreenState();
}

class _AddStoreScreenState extends ConsumerState<AddStoreScreen> {
  StoreDraft _d = StoreDraft();
  late final RepRepository _repo = ref.read(repRepositoryProvider);
  final _map = MapController();
  final _contactsForm = GlobalKey<FormState>();
  StreamSubscription<Fix>? _gps;
  Object? _gpsError;
  bool _mapReady = false;
  bool _busy = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
    _startGps();
  }

  @override
  void dispose() {
    unawaited(_gps?.cancel());
    if (!_finished) unawaited(_repo.setKv(StoreDraft.kvKey, _d.encode()));
    _d.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final saved = await _repo.kv(StoreDraft.kvKey);
    if (saved == null || !mounted) return;
    setState(() {
      _d.dispose();
      _d = StoreDraft.decode(saved);
    });
    final l = context.l;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      persist: false, // with an action Flutter keeps it up for good, covering the Next button
      backgroundColor: BrandTokens.ink3,
      content: Text(l.repDraftRestored, style: RepText.label()),
      action: SnackBarAction(label: l.repDiscardDraft, textColor: BrandTokens.yellow, onPressed: _discard),
    ));
  }

  Future<void> _discard() async {
    await _repo.setKv(StoreDraft.kvKey, null);
    if (!mounted) return;
    setState(() {
      _d.dispose();
      _d = StoreDraft();
    });
  }

  void _startGps() {
    setState(() => _gpsError = null);
    unawaited(_gps?.cancel());
    _gps = ref.read(locationServiceProvider).watch().listen(
      (f) {
        if (!mounted) return;
        setState(() {
          _d
            ..fixLat = f.lat
            ..fixLng = f.lng
            ..fixAccuracy = f.accuracyM;
        });
        if (!_d.adjusted && _mapReady) _map.move(LatLng(f.lat, f.lng), _map.camera.zoom);
      },
      onError: (Object e) {
        if (mounted) setState(() => _gpsError = e);
      },
    );
  }

  Future<void> _persist() => _repo.setKv(StoreDraft.kvKey, _d.encode());

  Thresholds get _t => ref.read(thresholdsProvider).value ?? const Thresholds({});

  void _go(int step) {
    setState(() => _d.step = step);
    unawaited(_persist());
  }

  String? _stepError(int step) {
    final l = context.l;
    switch (step) {
      case 0:
        if (_d.fixLat == null) return l.repWaitingGps;
        if ((_d.fixAccuracy ?? 9999) > _t.storeAccuracyM) {
          return l.repGpsTooWeak(context.n(_d.fixAccuracy!.round()), context.n(_t.storeAccuracyM.round()));
        }
        if (_d.adjusted && _pinMove() > _t.pinMaxMoveM) return l.repPinTooFar(context.n(_t.pinMaxMoveM.round()));
        if (_d.name.text.trim().isEmpty) return l.repNeedName;
        if (_d.territoryId == null) return l.repPickTerritory;
      case 1:
        if (_d.storefront == null) return l.repNeedStorefront;
      case 2:
        if (!(_contactsForm.currentState?.validate() ?? false)) return l.repFixContacts;
        if (_d.contacts.any((c) => c.roleCode == null)) return l.repPickRole;
      case 3:
        if (_d.hasWarehouse == null) return l.repAnswerWarehouse;
        if (_d.sizeCode == null) return l.repPickSize;
        if (_d.categoryCode == null) return l.repPickCategory;
    }
    return null;
  }

  double _pinMove() => _d.pinLat == null || _d.fixLat == null ? 0 : distanceM(_d.fixLat!, _d.fixLng!, _d.pinLat!, _d.pinLng!);

  Future<void> _next() async {
    final err = _stepError(_d.step);
    if (err != null) {
      repSnack(context, err, error: true);
      return;
    }
    if (_d.step < 3) {
      _go(_d.step + 1);
    } else {
      await _save();
    }
  }

  void _back() {
    if (_d.step == 0) {
      context.pop();
    } else {
      _go(_d.step - 1);
    }
  }

  // ------------------------------------------------------------------ photos

  Future<void> _capture(String kind) async {
    setState(() => _busy = true);
    try {
      final fix = _d.fixLat == null ? null : Fix(_d.fixLat!, _d.fixLng!, _d.fixAccuracy ?? 0);
      final p = await ref.read(photoServiceProvider).capture(kind, fix);
      if (p == null || !mounted) return;
      setState(() => kind == 'storefront' ? _d.storefront = p : _d.interior = p);
      await _persist();
    } catch (e) {
      if (mounted) repSnack(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------------ save

  Future<List<LocalStore>> _duplicates(LocalDb db) async {
    final near = await nearbyStores(db, _d.lat!, _d.lng!, _t.duplicateRadiusM);
    final phones = _d.contacts.map((c) => normalizePhone(c.phone.text)).whereType<String>().toSet();
    final byPhone = phones.isEmpty
        ? <LocalStore>[]
        : await db.customSelect(
            'select distinct s.* from stores s join store_contacts c on c.store_id = s.id '
            'where s.deleted_at is null and c.deleted_at is null and c.phone in (${List.filled(phones.length, '?').join(',')})',
            variables: [for (final p in phones) Variable.withString(p)],
            readsFrom: {db.stores, db.storeContacts},
          ).map((r) => db.stores.map(r.data)).get();
    return {for (final s in [...near, ...byPhone]) s.id: s}.values.toList();
  }

  Future<void> _save() async {
    final l = context.l;
    final db = ref.read(localDbProvider);
    setState(() => _busy = true);
    try {
      var notes = _d.notes.text.trim();
      final dups = await _duplicates(db);
      if (dups.isNotEmpty && mounted) {
        final choice = await showDialog<_DupChoice>(context: context, builder: (_) => _DuplicateDialog(stores: dups));
        if (choice == null || !mounted) return;
        if (choice.openId != null) {
          context.pushReplacement(RepRoutes.store(choice.openId!));
          return;
        }
        notes = [if (notes.isNotEmpty) notes, l.repDuplicateNote(choice.reason!)].join('\n');
      }
      final primary = _d.contacts.indexWhere((c) => c.primary);
      final id = await _repo.createStore(NewStore(
        name: _d.name.text.trim(),
        territoryId: _d.territoryId!,
        repId: ref.read(repUserProvider).id,
        address: _d.address.text.trim().isEmpty ? null : _d.address.text.trim(),
        lat: _d.lat!,
        lng: _d.lng!,
        accuracyM: _d.fixAccuracy,
        adjustedManually: _d.adjusted,
        sizeCode: _d.sizeCode!,
        categoryCode: _d.categoryCode!,
        hasWarehouse: _d.hasWarehouse!,
        isBenchmark: _d.benchmark,
        rating: _d.rating,
        notes: notes.isEmpty ? null : notes,
        contacts: [
          for (var i = 0; i < _d.contacts.length; i++)
            NewContact(
              fullName: _d.contacts[i].name.text.trim(),
              phone: normalizePhone(_d.contacts[i].phone.text)!,
              roleCode: _d.contacts[i].roleCode!,
              isPrimary: i == (primary < 0 ? 0 : primary),
            ),
        ],
        photos: [_d.storefront!, if (_d.interior != null) _d.interior!],
      ));
      _finished = true;
      await _repo.setKv(StoreDraft.kvKey, null);
      ref.read(syncControllerProvider.notifier).afterLocalWrite();
      if (!mounted) return;
      repSnack(context, l.repStoreSaved);
      context.pushReplacement(RepRoutes.store(id));
    } catch (e) {
      if (mounted) repSnack(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    ref.watch(thresholdsProvider); // keeps _t live: Riverpod 3 pauses providers nobody watches
    final l = context.l;
    final titles = [l.repStepLocation, l.repStepPhotos, l.repStepContact, l.repStepClassify];
    final nextLabels = [l.repNextPhotos, l.repNextContact, l.repNextClassify, l.repSaveStore];
    return PopScope(
      canPop: _d.step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: BrandTokens.ink,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
              child: Column(children: [
                RepTopBar(
                  title: l.repAddStoreTitle,
                  onBack: _back,
                  trailing: Text('${context.n(_d.step + 1)} / ${context.n(4)}', style: RepText.label(BrandTokens.yellow)),
                ),
                const SizedBox(height: RepTokens.md),
                RepStepper(step: _d.step),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.section, RepTokens.margin, RepTokens.lg),
                children: [
                  Row(children: [
                    Expanded(child: Text('${context.n(_d.step + 1)}. ${titles[_d.step]}', style: RepText.titleLg())),
                    if (_d.step == 0) _accuracyPill(context),
                  ]),
                  const SizedBox(height: RepTokens.lg),
                  ...switch (_d.step) {
                    0 => _locationStep(context),
                    1 => _photosStep(context),
                    2 => _contactsStep(context),
                    _ => _classifyStep(context),
                  },
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, 0, RepTokens.margin, RepTokens.lg),
              child: RepButton(
                label: nextLabels[_d.step],
                icon: _d.step == 3 ? Icons.check : Icons.arrow_forward,
                busy: _busy,
                onPressed: _next,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _accuracyPill(BuildContext context) {
    final acc = _d.fixAccuracy;
    if (acc == null) return RepPill(label: context.l.repGpsSearching, color: BrandTokens.ink3, textColor: BrandTokens.white);
    final good = acc <= _t.storeAccuracyM;
    return RepPill(label: context.l.repGpsAccuracy(context.n(acc.round())), color: good ? BrandTokens.success : BrandTokens.orange);
  }

  List<Widget> _locationStep(BuildContext context) {
    final l = context.l;
    final territories = ref.watch(localTerritoriesProvider).value ?? const [];
    if (_d.territoryId == null && territories.length == 1) _d.territoryId = territories.first.id;
    final lat = _d.lat, lng = _d.lng;
    final tooFar = _d.adjusted && _pinMove() > _t.pinMaxMoveM;
    return [
      Container(
        height: 280,
        clipBehavior: Clip.antiAlias,
        decoration: repBox(),
        child: lat == null
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (_gpsError == null)
                    const CircularProgressIndicator(color: BrandTokens.yellow)
                  else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: RepTokens.lg),
                      child: Text(
                        _gpsError is LocationException ? locationErrorText(context, _gpsError! as LocationException) : context.errorText(_gpsError!),
                        textAlign: TextAlign.center,
                        style: RepText.label(BrandTokens.danger),
                      ),
                    ),
                    const SizedBox(height: RepTokens.md),
                    RepButton(label: l.retry, expand: false, kind: RepButtonKind.dark, onPressed: _startGps),
                  ],
                ]),
              )
            : Stack(children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng!),
                    initialZoom: 18,
                    minZoom: 12,
                    maxZoom: 19,
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom),
                    onMapReady: () => _mapReady = true,
                    onPositionChanged: (camera, hasGesture) {
                      if (!hasGesture) return;
                      setState(() {
                        _d
                          ..adjusted = true
                          ..pinLat = camera.center.latitude
                          ..pinLng = camera.center.longitude;
                      });
                    },
                  ),
                  children: [
                    TileLayer(urlTemplate: Env.tileUrl, userAgentPackageName: Env.userAgentPackage, tileBuilder: darkModeTileBuilder),
                    if (_d.fixLat != null)
                      CircleLayer(circles: [
                        CircleMarker(
                          point: LatLng(_d.fixLat!, _d.fixLng!),
                          radius: _d.fixAccuracy ?? 0,
                          useRadiusInMeter: true,
                          color: BrandTokens.yellow.withValues(alpha: 0.12),
                          borderColor: BrandTokens.yellow,
                          borderStrokeWidth: 1,
                        ),
                      ]),
                  ],
                ),
                // The pin stays centred; dragging the map moves the store position under it.
                IgnorePointer(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -34),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: RepTokens.md, vertical: 2),
                          decoration: repBox(radius: RepTokens.radiusControl),
                          child: Text(l.repDragToAdjust, style: RepText.labelSm()),
                        ),
                        const SizedBox(height: RepTokens.xs),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tooFar ? BrandTokens.danger : BrandTokens.yellow,
                            border: Border.all(color: BrandTokens.line, width: RepTokens.border),
                            boxShadow: const [BoxShadow(color: BrandTokens.line, offset: Offset(RepTokens.shadow, RepTokens.shadow))],
                          ),
                          child: const Icon(Icons.location_on, color: BrandTokens.line, size: 26),
                        ),
                      ]),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: RepTokens.md,
                  end: RepTokens.md,
                  child: RepIconButton(
                    icon: Icons.my_location,
                    tooltip: l.recenter,
                    iconColor: BrandTokens.yellow,
                    onPressed: () {
                      if (_d.fixLat == null) return;
                      setState(() {
                        _d
                          ..adjusted = false
                          ..pinLat = null
                          ..pinLng = null;
                      });
                      _map.move(LatLng(_d.fixLat!, _d.fixLng!), 18);
                    },
                  ),
                ),
              ]),
      ),
      const SizedBox(height: RepTokens.md),
      RepCard(
        padding: const EdgeInsets.all(RepTokens.md),
        child: Row(children: [
          Expanded(child: Text(_d.adjusted ? l.repCoordsAdjusted : l.repCoordsCaptured, style: RepText.body())),
          Text(lat == null ? l.none : '${lat.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}', textDirection: TextDirection.ltr, style: RepText.label()),
        ]),
      ),
      if (tooFar) ...[
        const SizedBox(height: RepTokens.sm),
        Text(l.repPinTooFar(context.n(_t.pinMaxMoveM.round())), style: RepText.labelSm(BrandTokens.danger)),
      ],
      const SizedBox(height: RepTokens.lg),
      RepField(label: l.repStoreName, hint: l.repStoreNameHint, controller: _d.name),
      const SizedBox(height: RepTokens.md),
      RepField(label: l.repAddress, hint: l.repAddressHint, controller: _d.address),
      if (territories.length > 1) ...[
        const SizedBox(height: RepTokens.md),
        Text(l.repTerritory, style: RepText.label()),
        const SizedBox(height: RepTokens.xs),
        Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.sm, children: [
          for (final t in territories)
            RepChip(
              label: context.isAr ? t.nameAr : (t.nameEn ?? t.nameAr),
              selected: _d.territoryId == t.id,
              onTap: () => setState(() => _d.territoryId = t.id),
            ),
        ]),
      ],
    ];
  }

  List<Widget> _photosStep(BuildContext context) {
    final l = context.l;
    Widget tile(String kind, NewPhoto? photo, String title, String hint) => photo == null
        ? GestureDetector(
            onTap: _busy ? null : () => _capture(kind),
            child: CustomPaint(
              painter: DashedBorderPainter(),
              child: SizedBox(
                height: 168,
                width: double.infinity,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: repBox(color: BrandTokens.ink3, radius: RepTokens.radiusControl),
                    child: const Icon(Icons.add_a_photo, color: BrandTokens.yellow, size: 28),
                  ),
                  const SizedBox(height: RepTokens.sm),
                  Text(title, style: RepText.title()),
                  Text(hint, style: RepText.body()),
                ]),
              ),
            ),
          )
        : Container(
            height: 200,
            clipBehavior: Clip.antiAlias,
            decoration: repBox(),
            child: Stack(fit: StackFit.expand, children: [
              RepPhoto(photo: LocalPhoto(
                id: '',
                storeId: '',
                kind: kind,
                takenAt: photo.takenAt,
                localPath: photo.path,
                uploaded: false,
              )),
              PositionedDirectional(
                top: RepTokens.sm,
                start: RepTokens.sm,
                child: Row(children: [
                  RepPill(label: title, color: BrandTokens.ink2, textColor: BrandTokens.white),
                  const SizedBox(width: RepTokens.xs),
                  RepPill(label: l.repCaptured, color: BrandTokens.success),
                ]),
              ),
              PositionedDirectional(
                bottom: RepTokens.sm,
                end: RepTokens.sm,
                child: RepButton(label: l.repRetake, icon: Icons.photo_camera, expand: false, height: 40, kind: RepButtonKind.dark, onPressed: () => _capture(kind)),
              ),
            ]),
          );
    return [
      Text(l.repPhotosHint, style: RepText.body()),
      const SizedBox(height: RepTokens.lg),
      tile('storefront', _d.storefront, l.repStorefront, l.repTapToOpenCamera),
      const SizedBox(height: RepTokens.md),
      tile('interior', _d.interior, l.repInterior, l.repOptional),
    ];
  }

  List<Widget> _contactsStep(BuildContext context) {
    final l = context.l;
    final roles = (ref.watch(localLookupsProvider).value ?? const []).ofKind('contact_role');
    return [
      Text(l.repContactHint, style: RepText.body()),
      const SizedBox(height: RepTokens.lg),
      Form(
        key: _contactsForm,
        child: Column(children: [
          for (var i = 0; i < _d.contacts.length; i++) ...[
            if (i > 0) const SizedBox(height: RepTokens.md),
            RepCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (_d.contacts.length > 1)
                  Row(children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        for (final c in _d.contacts) {
                          c.primary = false;
                        }
                        _d.contacts[i].primary = true;
                      }),
                      child: Row(children: [
                        Icon(_d.contacts[i].primary ? Icons.star : Icons.star_border, color: BrandTokens.yellow),
                        const SizedBox(width: RepTokens.xs),
                        Text(l.repPrimaryContact, style: RepText.labelSm(_d.contacts[i].primary ? BrandTokens.yellow : BrandTokens.mute)),
                      ]),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l.delete,
                      icon: const Icon(Icons.close, color: BrandTokens.mute),
                      onPressed: () => setState(() {
                        final removed = _d.contacts.removeAt(i);
                        if (removed.primary) _d.contacts.first.primary = true;
                        removed.dispose();
                      }),
                    ),
                  ]),
                RepField(
                  label: l.repFullName,
                  controller: _d.contacts[i].name,
                  validator: (v) => (v ?? '').trim().isEmpty ? l.required : null,
                ),
                const SizedBox(height: RepTokens.md),
                RepField(
                  label: l.repMobile,
                  hint: '07XX XXX XXXX',
                  controller: _d.contacts[i].phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  validator: (v) => normalizePhone(v ?? '') == null ? l.invalidPhone : null,
                ),
                const SizedBox(height: RepTokens.md),
                Text(l.repRole, style: RepText.label()),
                const SizedBox(height: RepTokens.xs),
                Row(children: [
                  for (var r = 0; r < roles.length; r++) ...[
                    if (r > 0) const SizedBox(width: RepTokens.sm),
                    Expanded(
                      child: RepChip(
                        label: context.isAr ? roles[r].labelAr : roles[r].labelEn,
                        expand: true,
                        selected: _d.contacts[i].roleCode == roles[r].code,
                        onTap: () => setState(() => _d.contacts[i].roleCode = roles[r].code),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ],
        ]),
      ),
      const SizedBox(height: RepTokens.md),
      TextButton.icon(
        onPressed: () => setState(() => _d.contacts.add(ContactDraft())),
        icon: const Icon(Icons.person_add_alt, color: BrandTokens.yellow),
        label: Text(l.repAddContact, style: RepText.label(BrandTokens.yellow)),
      ),
    ];
  }

  List<Widget> _classifyStep(BuildContext context) {
    final l = context.l;
    final lookups = ref.watch(localLookupsProvider).value ?? const [];
    final sizes = lookups.ofKind('store_size');
    final cats = lookups.ofKind('store_category');
    String label(LocalLookup o) => context.isAr ? o.labelAr : o.labelEn;
    return [
      RepCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(l.repHasWarehouseQ, style: RepText.title())),
            for (final yes in [true, false]) ...[
              const SizedBox(width: RepTokens.sm),
              RepChip(
                label: yes ? l.yes : l.no,
                selected: _d.hasWarehouse == yes,
                onTap: () => setState(() {
                  _d.hasWarehouse = yes;
                  // Plan 10.4: a warehouse means "large"; otherwise the rep picks medium or small.
                  _d.sizeCode = yes ? 'large' : (_d.sizeCode == 'large' ? null : _d.sizeCode);
                }),
              ),
            ],
          ]),
          const SizedBox(height: RepTokens.lg),
          Text(l.repStoreSize, style: RepText.label()),
          const SizedBox(height: RepTokens.xs),
          Row(children: [
            for (var i = 0; i < sizes.length; i++) ...[
              if (i > 0) const SizedBox(width: RepTokens.sm),
              Expanded(
                child: Opacity(
                  opacity: _sizeAllowed(sizes[i].code) ? 1 : 0.4,
                  child: RepChip(
                    label: label(sizes[i]),
                    expand: true,
                    selected: _d.sizeCode == sizes[i].code,
                    onTap: _sizeAllowed(sizes[i].code) ? () => setState(() => _d.sizeCode = sizes[i].code) : null,
                  ),
                ),
              ),
            ],
          ]),
          const SizedBox(height: RepTokens.lg),
          Text(l.repCategory, style: RepText.label()),
          const SizedBox(height: RepTokens.xs),
          Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.sm, children: [
            for (final c in cats)
              RepChip(
                label: label(c),
                selectedColor: BrandTokens.orange,
                selected: _d.categoryCode == c.code,
                onTap: () => setState(() => _d.categoryCode = c.code),
              ),
          ]),
          const SizedBox(height: RepTokens.lg),
          Row(children: [
            Expanded(child: Text(l.repBenchmarkStore, style: RepText.title())),
            RepToggle(value: _d.benchmark, onChanged: (v) => setState(() => _d.benchmark = v)),
          ]),
          const SizedBox(height: RepTokens.lg),
          Text(l.repBusinessRating, style: RepText.label()),
          const SizedBox(height: RepTokens.xs),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: context.n(i),
                padding: EdgeInsets.zero,
                onPressed: () => setState(() => _d.rating = _d.rating == i ? null : i),
                icon: Icon((_d.rating ?? 0) >= i ? Icons.star_rounded : Icons.star_outline_rounded, size: 34, color: BrandTokens.yellow),
              ),
          ]),
        ]),
      ),
      const SizedBox(height: RepTokens.md),
      RepField(label: l.fieldNotes, hint: l.repNotesHint, controller: _d.notes, maxLines: 3),
    ];
  }

  bool _sizeAllowed(String code) => switch (_d.hasWarehouse) {
        null => false,
        true => code == 'large',
        false => code != 'large',
      };
}

class _DupChoice {
  const _DupChoice.open(String id)
      : openId = id,
        reason = null;
  const _DupChoice.proceed(String r)
      : openId = null,
        reason = r;
  final String? openId;
  final String? reason;
}

/// Plan 13: same phone or a store within the duplicate radius. Open the existing store or continue with a reason.
class _DuplicateDialog extends StatefulWidget {
  const _DuplicateDialog({required this.stores});

  final List<LocalStore> stores;

  @override
  State<_DuplicateDialog> createState() => _DuplicateDialogState();
}

class _DuplicateDialogState extends State<_DuplicateDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Dialog(
      backgroundColor: BrandTokens.ink2,
      insetPadding: const EdgeInsets.all(RepTokens.margin),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RepTokens.radiusCard), side: const BorderSide(color: BrandTokens.line, width: 2)),
      child: Padding(
        padding: const EdgeInsets.all(RepTokens.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.warning_amber_rounded, color: BrandTokens.orange),
            const SizedBox(width: RepTokens.sm),
            Expanded(child: Text(l.repDuplicateTitle, style: RepText.headline())),
          ]),
          const SizedBox(height: RepTokens.sm),
          Text(l.repDuplicateBody, style: RepText.body()),
          const SizedBox(height: RepTokens.md),
          for (final s in widget.stores.take(3)) ...[
            RepCard(
              color: BrandTokens.ink3,
              padding: const EdgeInsets.all(RepTokens.md),
              onTap: () => Navigator.pop(context, _DupChoice.open(s.id)),
              child: Row(children: [
                Expanded(child: Text(s.name, style: RepText.title())),
                Text(l.repOpenStore, style: RepText.labelSm(BrandTokens.yellow)),
              ]),
            ),
            const SizedBox(height: RepTokens.sm),
          ],
          const SizedBox(height: RepTokens.sm),
          RepField(label: l.repDuplicateReason, controller: _reason, maxLines: 2),
          const SizedBox(height: RepTokens.md),
          Row(children: [
            Expanded(child: RepButton(label: l.cancel, kind: RepButtonKind.dark, onPressed: () => Navigator.pop(context))),
            const SizedBox(width: RepTokens.sm),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _reason,
                builder: (_, v, _) => RepButton(
                  label: l.repContinueAnyway,
                  onPressed: v.text.trim().isEmpty ? null : () => Navigator.pop(context, _DupChoice.proceed(v.text.trim())),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
