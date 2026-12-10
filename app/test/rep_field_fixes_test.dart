// Fixes from the first full run on an Android emulator (2026-12-10).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/core/theme/app_theme.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/rep_repository.dart';
import 'package:mrj/features/rep/rep_providers.dart';
import 'package:mrj/features/rep/services/device_services.dart';
import 'package:mrj/features/rep/visit_screen.dart';

class _IdleSync extends SyncController {
  @override
  SyncState build() => const SyncState();
  @override
  void afterLocalWrite() {}
}

/// Records check-outs instead of writing them: the point is whether the call is made at all.
class _RecordingRepo extends RepRepository {
  _RecordingRepo(super.db);
  final checkOuts = <(String, int?, double?)>[];
  @override
  Future<void> checkOut({required String visitId, required double? lat, required double? lng, required int? cooperation, required String? summary}) async =>
      checkOuts.add((visitId, cooperation, lat));
}

/// A GPS fix that arrives only when the test says so.
class _SlowGps extends LocationService {
  final fix = Completer<Fix>();
  @override
  Future<Fix> current() => fix.future;
}

NewStore _store(String name, double lat, double lng) => NewStore(
      name: name,
      territoryId: 't1',
      repId: 'rep1',
      lat: lat,
      lng: lng,
      accuracyM: 8,
      sizeCode: 'medium',
      categoryCode: 'grocery',
      contacts: const [NewContact(fullName: 'Ali', phone: '+9647701234567', roleCode: 'owner', isPrimary: true)],
      photos: [NewPhoto(kind: 'storefront', path: 'p.jpg', takenAt: DateTime.utc(2026, 12, 10))],
    );

void main() {
  test('store-linked tables are indexed by store_id', () async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    for (final t in ['store_contacts', 'visits', 'photos', 'tasks']) {
      final rows = await db.customSelect("PRAGMA index_list('$t')").get();
      expect(rows.map((r) => r.read<String>('name')), contains('${t}_store_id'), reason: t);
    }
  });

  test('map pins are the stores nearest the centre, whatever the list search says', () async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = RepRepository(db);
    await repo.createStore(_store('far', 32.60, 44.40));
    await repo.createStore(_store('near', 32.501, 44.40));
    await repo.createStore(_store('mid', 32.52, 44.40));
    final c = ProviderContainer(overrides: [localDbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    c.read(storeQueryProvider.notifier).setText('no such store');

    final got = Completer<List<LocalStore>>();
    c.listen(mapStoresProvider((32.5, 44.4)), (_, next) {
      if (next.hasValue && !got.isCompleted) got.complete(next.value);
    }, fireImmediately: true);
    final pins = await got.future.timeout(const Duration(seconds: 5));
    expect(pins.map((s) => s.name), ['near', 'mid', 'far']);
  });

  testWidgets('check-out is kept when the rep leaves the screen while the GPS fix is pending', (tester) async {
    late LocalDb db;
    late String visitId;
    await tester.runAsync(() async {
      db = LocalDb(NativeDatabase.memory());
      final repo = RepRepository(db);
      final storeId = await repo.createStore(_store('shop', 32.5, 44.4));
      visitId = await repo.checkIn(storeId: storeId, repId: 'rep1', lat: 32.5, lng: 44.4, distanceM: 3);
    });
    final repo = _RecordingRepo(db);
    final gps = _SlowGps();
    final show = ValueNotifier(true);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        repRepositoryProvider.overrideWithValue(repo),
        syncControllerProvider.overrideWith(_IdleSync.new),
        locationServiceProvider.overrideWithValue(gps),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('ar'),
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
        home: ValueListenableBuilder(
          valueListenable: show,
          builder: (_, s, _) => s ? VisitScreen(visitId: visitId) : const SizedBox(),
        ),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tester.tap(find.text('٣'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pump();

    show.value = false; // the rep goes back before the fix arrives
    await tester.pump();
    gps.fix.complete(const Fix(32.5, 44.4, 5));
    await tester.pump();

    expect(repo.checkOuts, [(visitId, 3, 32.5)]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => db.close());
  });
}
