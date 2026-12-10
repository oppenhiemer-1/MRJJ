import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/sync_engine.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/data/providers.dart';
import 'package:mrj/features/rep/rep_providers.dart';

/// Engine stand-in: the controller's own steps (claim, auto-close, thresholds) run for real.
class _Engine implements SyncEngine {
  var runs = 0;

  @override
  Future<SyncReport> run() async {
    runs++;
    return const SyncReport(pulled: 3);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Signed in as [user] until [signOut].
class _Session extends SessionController {
  _Session(this.user);
  final AppUser user;

  @override
  Future<AppUser?> build() async => user;

  void signOut() => state = const AsyncData(null);
}

final _user = AppUser.fromJson({'id': 'u1', 'username': 'rep01', 'full_name': 'Rep', 'role': 'rep', 'territory_ids': <String>[]});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var listening = false;

  setUp(() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/connectivity'), (_) async => ['wifi']);
    messenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(onListen: (_, _) => listening = true, onCancel: (_) => listening = false),
    );
  });

  Future<SyncState> firstSync(ProviderContainer c) {
    final done = Completer<SyncState>();
    c.listen<SyncState>(syncControllerProvider, (_, s) {
      if (!s.running && s.last != null && !done.isCompleted) done.complete(s);
    }, fireImmediately: true);
    return done.future.timeout(const Duration(seconds: 5));
  }

  // Regression: run() awaited ref.read(thresholdsProvider.future); Riverpod 3 pauses unwatched
  // providers, so the first sync after sign-in never finished on a real phone.
  test('the first sync finishes without any screen watching the thresholds', () async {
    final db = LocalDb(NativeDatabase.memory());
    final c = ProviderContainer(overrides: [
      localDbProvider.overrideWithValue(db),
      sessionProvider.overrideWith(() => _Session(_user)),
      syncEngineProvider.overrideWithValue(_Engine()),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });

    // Building the controller starts the first sync, as signing in does.
    final state = await firstSync(c);
    expect(state.last!.pulled, 3);
  });

  // Regression: the triggers outlived sign-out and every run threw reading the missing rep.
  test('signing out stops the sync triggers', () async {
    final db = LocalDb(NativeDatabase.memory());
    final engine = _Engine();
    final c = ProviderContainer(overrides: [
      localDbProvider.overrideWithValue(db),
      sessionProvider.overrideWith(() => _Session(_user)),
      syncEngineProvider.overrideWithValue(engine),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });

    await firstSync(c);
    expect(listening, isTrue);

    (c.read(sessionProvider.notifier) as _Session).signOut();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(syncControllerProvider).running, isFalse);
    expect(listening, isFalse); // connectivity listener cancelled with the periodic timer
    expect(engine.runs, 1);
  });

  test('readThresholds falls back to the plan defaults and reads stored values', () async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    expect((await readThresholds(db)).checkinRadiusM, 100);
    await db.into(db.settings).insert(LocalSetting(key: 'checkin_radius_m', value: 60));
    expect((await readThresholds(db)).checkinRadiusM, 60);
  });
}
