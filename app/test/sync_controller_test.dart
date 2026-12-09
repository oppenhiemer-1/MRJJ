import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/sync_engine.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/features/rep/rep_providers.dart';

/// Engine stand-in: the controller's own steps (claim, auto-close, thresholds) run for real.
class _Engine implements SyncEngine {
  @override
  Future<SyncReport> run() async => const SyncReport(pulled: 3);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/connectivity'), (_) async => ['wifi']);
    messenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
  });

  // Regression: run() awaited ref.read(thresholdsProvider.future); Riverpod 3 pauses unwatched
  // providers, so the first sync after sign-in never finished on a real phone.
  test('the first sync finishes without any screen watching the thresholds', () async {
    final db = LocalDb(NativeDatabase.memory());
    final user = AppUser.fromJson({'id': 'u1', 'username': 'rep01', 'full_name': 'Rep', 'role': 'rep', 'territory_ids': <String>[]});
    final c = ProviderContainer(overrides: [
      localDbProvider.overrideWithValue(db),
      repUserProvider.overrideWithValue(user),
      syncEngineProvider.overrideWithValue(_Engine()),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });

    // Building the controller starts the first sync, as signing in does.
    final done = Completer<SyncState>();
    c.listen<SyncState>(syncControllerProvider, (_, s) {
      if (!s.running && s.last != null && !done.isCompleted) done.complete(s);
    });
    final state = await done.future.timeout(const Duration(seconds: 5));
    expect(state.last!.pulled, 3);
  });

  test('readThresholds falls back to the plan defaults and reads stored values', () async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    expect((await readThresholds(db)).checkinRadiusM, 100);
    await db.into(db.settings).insert(LocalSetting(key: 'checkin_radius_m', value: 60));
    expect((await readThresholds(db)).checkinRadiusM, 60);
  });
}
