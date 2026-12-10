import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/data/providers.dart';
import 'package:mrj/features/rep/lock/app_lock.dart';
import 'package:mrj/features/rep/rep_providers.dart';

/// The phone's lock: answers prompts from [results] in order, or waits on [hold] when set.
class _FakeLock implements DeviceLock {
  _FakeLock({this.hasLock = true, List<UnlockResult>? results}) : results = results ?? [UnlockResult.unlocked];

  bool hasLock;
  final List<UnlockResult> results;
  Completer<UnlockResult>? hold;
  int prompts = 0;
  UnlockTexts? lastTexts;

  @override
  Future<bool> isSet() async => hasLock;

  @override
  Future<UnlockResult> unlock(UnlockTexts texts) async {
    prompts++;
    lastTexts = texts;
    if (hold != null) return hold!.future;
    return results.isEmpty ? UnlockResult.failed : results.removeAt(0);
  }
}

/// Session that restores [restored] at start-up (a saved session) and can sign in and out.
class _Session extends SessionController {
  _Session(this.restored);
  final AppUser? restored;

  @override
  Future<AppUser?> build() async => restored;

  void signIn(AppUser u) => state = AsyncData(u);
  void signOut() => state = const AsyncData(null);
}

class _Arabic extends LocaleController {
  @override
  Locale build() => const Locale('ar');
}

final rep = AppUser.fromJson({'id': 'u1', 'username': 'rep01', 'full_name': 'Rep', 'role': 'rep', 'territory_ids': <String>[]});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalDb db;
  late DateTime now;
  setUp(() {
    db = LocalDb(NativeDatabase.memory());
    now = DateTime(2026, 12, 10, 9);
  });
  tearDown(() => db.close());

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

  List<Override> overrides(_FakeLock lock, AppUser? restored) => [
        localDbProvider.overrideWithValue(db),
        deviceLockProvider.overrideWithValue(lock),
        lockClockProvider.overrideWithValue(() => now),
        sessionProvider.overrideWith(() => _Session(restored)),
        localeProvider.overrideWith(_Arabic.new),
      ];

  /// A container with the lock running, as the gate keeps it.
  Future<(ProviderContainer, AppLockController)> start(_FakeLock lock, {AppUser? restored}) async {
    final c = ProviderContainer(overrides: overrides(lock, restored));
    addTearDown(c.dispose);
    c.listen(appLockProvider, (_, _) {});
    await settle();
    return (c, c.read(appLockProvider.notifier));
  }

  /// Signs in fresh (no lock), as the sign-in screen does.
  Future<(ProviderContainer, AppLockController)> signedIn(_FakeLock lock) async {
    final (c, ctrl) = await start(lock);
    (c.read(sessionProvider.notifier) as _Session).signIn(rep);
    await settle();
    return (c, ctrl);
  }

  Future<void> away(AppLockController ctrl, Duration d) async {
    ctrl.backgrounded();
    await settle();
    now = now.add(d);
    ctrl.foregrounded();
    ctrl.resumed();
    await settle();
  }

  group('app lock (plan 10.1)', () {
    test('a saved session after a cold start is locked until the phone lock is passed', () async {
      final lock = _FakeLock();
      final seen = <AppLockState>[];
      final c = ProviderContainer(overrides: overrides(lock, rep));
      addTearDown(c.dispose);
      c.listen(appLockProvider, (_, s) => seen.add(s), fireImmediately: true);
      await settle();

      expect(lock.prompts, 1);
      expect(lock.lastTexts!.reason, lookupL10n(const Locale('ar')).appLockReason);
      expect(seen.map((s) => (s.covered, s.locked)), containsAllInOrder([(true, false), (true, true), (false, false)]));
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('a phone with no lock set is never blocked', () async {
      final lock = _FakeLock(hasLock: false);
      final (c, ctrl) = await start(lock, restored: rep);
      expect(c.read(appLockProvider).covered, isFalse);
      await away(ctrl, const Duration(hours: 2));
      expect(c.read(appLockProvider).covered, isFalse);
      expect(lock.prompts, 0);
    });

    test('signing in does not ask for the phone lock right away', () async {
      final lock = _FakeLock();
      final (c, _) = await signedIn(lock);
      expect(c.read(appLockProvider).covered, isFalse);
      expect(lock.prompts, 0);
    });

    test('locks after the default 5 minutes away until the server setting has synced', () async {
      final lock = _FakeLock();
      final (c, ctrl) = await signedIn(lock);
      await away(ctrl, const Duration(minutes: 4, seconds: 59));
      expect(lock.prompts, 0);
      ctrl.backgrounded();
      now = now.add(const Duration(minutes: 5));
      ctrl.foregrounded();
      // Covered before the next frame, so no data shows while the phone lock is checked.
      expect(c.read(appLockProvider).covered, isTrue);
      ctrl.resumed();
      await settle();
      expect(lock.prompts, 1);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('uses the server setting app_lock_minutes', () async {
      await db.into(db.settings).insert(LocalSetting(key: 'app_lock_minutes', value: 2));
      final lock = _FakeLock();
      final (_, ctrl) = await signedIn(lock);
      await away(ctrl, const Duration(minutes: 1, seconds: 59));
      expect(lock.prompts, 0);
      await away(ctrl, const Duration(minutes: 2));
      expect(lock.prompts, 1);

      // A change synced while the app is open applies from the next absence.
      await db.into(db.settings).insertOnConflictUpdate(LocalSetting(key: 'app_lock_minutes', value: 0));
      await away(ctrl, const Duration(seconds: 1));
      expect(lock.prompts, 2);
    });

    test('a cancelled prompt keeps the app locked; the button asks again', () async {
      final lock = _FakeLock(results: [UnlockResult.failed, UnlockResult.unlocked]);
      final (c, ctrl) = await start(lock, restored: rep);
      expect(c.read(appLockProvider).locked, isTrue);
      expect(c.read(appLockProvider).failed, isTrue);

      // iOS reports "resumed" when the Face ID sheet closes; that must not loop the prompt.
      ctrl.resumed();
      await settle();
      expect(lock.prompts, 1);

      await ctrl.unlock();
      expect(lock.prompts, 2);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('leaving and coming back to the lock screen asks again by itself', () async {
      final lock = _FakeLock(results: [UnlockResult.failed, UnlockResult.unlocked]);
      final (c, ctrl) = await start(lock, restored: rep);
      expect(c.read(appLockProvider).failed, isTrue);
      await away(ctrl, const Duration(seconds: 3));
      expect(lock.prompts, 2);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('the passcode screen sending the app to the background does not lock it again', () async {
      final lock = _FakeLock()..hold = Completer();
      final (c, ctrl) = await start(lock, restored: rep);
      expect(c.read(appLockProvider).prompting, isTrue);

      await away(ctrl, const Duration(minutes: 10)); // Android's PIN screen is its own activity
      expect(lock.prompts, 1);

      lock.hold!.complete(UnlockResult.unlocked);
      await settle();
      expect(c.read(appLockProvider).covered, isFalse);
      ctrl.foregrounded();
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('a lock removed while away lets the rep in', () async {
      final lock = _FakeLock(results: [UnlockResult.noDeviceLock]);
      final (c, _) = await start(lock, restored: rep);
      expect(lock.prompts, 1);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('signing out drops the lock and the absence timer', () async {
      final lock = _FakeLock(results: [UnlockResult.failed]);
      final (c, ctrl) = await start(lock, restored: rep);
      expect(c.read(appLockProvider).locked, isTrue);
      (c.read(sessionProvider.notifier) as _Session).signOut();
      await settle();
      expect(c.read(appLockProvider).covered, isFalse);
      await away(ctrl, const Duration(hours: 1));
      expect(c.read(appLockProvider).covered, isFalse);
      expect(lock.prompts, 1);
    });

    test('prompt errors: only a phone without a lock gets through', () {
      expect(unlockResultFor(LocalAuthExceptionCode.noCredentialsSet, deviceHasLock: true), UnlockResult.noDeviceLock);
      expect(unlockResultFor(LocalAuthExceptionCode.userCanceled, deviceHasLock: false), UnlockResult.noDeviceLock);
      for (final code in [
        LocalAuthExceptionCode.userCanceled,
        LocalAuthExceptionCode.temporaryLockout,
        LocalAuthExceptionCode.biometricLockout,
        LocalAuthExceptionCode.systemCanceled,
        LocalAuthExceptionCode.uiUnavailable,
      ]) {
        expect(unlockResultFor(code, deviceHasLock: true), UnlockResult.failed, reason: code.name);
      }
    });
  });

  testWidgets('the gate hides the rep app while locked and shows it after unlocking', (tester) async {
    final lock = _FakeLock(results: [UnlockResult.failed, UnlockResult.unlocked, UnlockResult.unlocked]);
    Future<void> settleUi() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(settle);
        await tester.pump();
      }
    }

    await tester.pumpWidget(ProviderScope(
      overrides: overrides(lock, rep),
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
        builder: (_, child) => AppLockGate(child: child!),
        home: const Scaffold(body: Text('store list')),
      ),
    ));
    await settleUi();
    final l = lookupL10n(const Locale('ar'));
    expect(find.text('store list'), findsNothing);
    expect(find.text(l.appLockTitle), findsOneWidget);
    expect(find.text(l.appLockFailed), findsOneWidget);

    await tester.tap(find.text(l.appLockUnlock));
    await settleUi();
    expect(find.text('store list'), findsOneWidget);
    expect(find.text(l.appLockTitle), findsNothing);
    expect(lock.prompts, 2);

    // Away longer than the lock time, through the app's real lifecycle events.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settleUi();
    now = now.add(const Duration(minutes: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('store list'), findsNothing, reason: 'covered as soon as the app is visible, before it resumes');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleUi();
    expect(lock.prompts, 3);
    expect(find.text('store list'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
