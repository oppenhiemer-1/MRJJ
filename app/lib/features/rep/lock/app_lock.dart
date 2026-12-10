import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/local/local_db.dart';
import '../../../data/providers.dart';
import '../rep_providers.dart';
import '../widgets/rep_ui.dart';

/// App lock on reopen (plan 10.1): after the rep app has been away for the server's `app_lock_minutes`, or
/// after a cold start with a saved session, the phone's own lock (Face ID, fingerprint or passcode) is asked
/// before any data shows. Works offline. A phone with no lock set is never blocked.

/// Default absence before the app locks, until the server's `app_lock_minutes` has synced.
const defaultAppLockMinutes = 5.0;

enum UnlockResult { unlocked, failed, noDeviceLock }

/// Texts for the system prompt, in the app's language.
class UnlockTexts {
  const UnlockTexts({required this.reason, required this.title, required this.hint, required this.cancel});
  final String reason;
  final String title;
  final String hint;
  final String cancel;
}

/// The phone's own lock screen check.
abstract class DeviceLock {
  /// Whether the phone has a lock (passcode, PIN, pattern, or biometrics backed by one).
  Future<bool> isSet();

  Future<UnlockResult> unlock(UnlockTexts texts);
}

/// What a failed prompt means: a phone without any lock is let through; anything else stays locked.
UnlockResult unlockResultFor(LocalAuthExceptionCode code, {required bool deviceHasLock}) =>
    code == LocalAuthExceptionCode.noCredentialsSet || !deviceHasLock ? UnlockResult.noDeviceLock : UnlockResult.failed;

class LocalAuthDeviceLock implements DeviceLock {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isSet() async {
    // The Windows preview of the rep app never locks.
    if (!(Platform.isIOS || Platform.isAndroid)) return false;
    try {
      return await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  @override
  Future<UnlockResult> unlock(UnlockTexts texts) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: texts.reason,
        authMessages: [
          AndroidAuthMessages(signInTitle: texts.title, signInHint: texts.hint, cancelButton: texts.cancel),
          IOSAuthMessages(cancelButton: texts.cancel),
        ],
      );
      return ok ? UnlockResult.unlocked : UnlockResult.failed;
    } on LocalAuthException catch (e) {
      return unlockResultFor(e.code, deviceHasLock: await isSet());
    }
  }
}

final deviceLockProvider = Provider<DeviceLock>((_) => LocalAuthDeviceLock());

/// Clock for the absence timer; tests replace it.
final lockClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Absence before the app locks: the server setting `app_lock_minutes`, delivered through sync.
Future<Duration> readAppLockAfter(LocalDb db) async {
  final row = await (db.select(db.settings)..where((s) => s.key.equals('app_lock_minutes'))).getSingleOrNull();
  return Duration(seconds: ((row?.value ?? defaultAppLockMinutes) * 60).round());
}

@immutable
class AppLockState {
  const AppLockState({this.covered = false, this.locked = false, this.prompting = false, this.failed = false});

  /// The app's screens are hidden. True while checking whether the phone has a lock, and while locked.
  final bool covered;

  /// Waiting for the rep to unlock.
  final bool locked;

  /// The system prompt is open.
  final bool prompting;

  /// The last prompt did not unlock (cancelled or not recognised).
  final bool failed;

  static const open = AppLockState();
}

class AppLockController extends Notifier<AppLockState> {
  DateTime? _awaySince;
  late bool _resumed;
  Duration _lockAfter = Duration(seconds: (defaultAppLockMinutes * 60).round());

  @override
  AppLockState build() {
    // The app can start in the background (e.g. shift tracking); the prompt waits until it is in front.
    final life = WidgetsBinding.instance.lifecycleState;
    _resumed = life == null || life == AppLifecycleState.resumed;
    ref.listen(sessionProvider, (prev, next) {
      final user = next.value;
      if (user == null) {
        _awaySince = null;
        state = AppLockState.open; // signed out: the sign-in screen needs no lock
      } else if (prev == null || prev.isLoading) {
        unawaited(_lockIfDeviceHasLock()); // a saved session came back after a cold start
      }
    });
    final session = ref.read(sessionProvider);
    if (!session.isLoading && session.value != null) {
      Future.microtask(_lockIfDeviceHasLock);
    }
    unawaited(_loadLockAfter());
    return AppLockState.open;
  }

  bool get _signedIn => ref.read(sessionProvider).value != null;

  Future<void> _loadLockAfter() async {
    try {
      _lockAfter = await readAppLockAfter(ref.read(localDbProvider));
    } on Object {
      // Keep the last known value; the database may be closing.
    }
  }

  /// The app went to the background (or the phone was locked).
  void backgrounded() {
    _resumed = false;
    // The Android passcode screen sends the app to the background while the prompt is open.
    if (state.prompting || !_signedIn) return;
    // Locked already: ask again when the rep comes back, even after a cancelled prompt.
    if (state.failed) state = const AppLockState(covered: true, locked: true);
    _awaySince ??= ref.read(lockClockProvider)();
    unawaited(_loadLockAfter());
  }

  /// The app is visible again: cover it right away if it was away long enough, before any frame shows data.
  void foregrounded() {
    final since = _awaySince;
    _awaySince = null;
    if (since == null || state.covered || !_signedIn) return;
    if (ref.read(lockClockProvider)().difference(since) >= _lockAfter) unawaited(_lockIfDeviceHasLock());
  }

  /// The app has focus again: the system prompt can be shown.
  void resumed() {
    _resumed = true;
    if (state.locked && !state.prompting && !state.failed) unawaited(unlock());
  }

  Future<void> _lockIfDeviceHasLock() async {
    if (state.covered) return;
    state = const AppLockState(covered: true);
    final hasLock = await ref.read(deviceLockProvider).isSet();
    if (!hasLock || !_signedIn) {
      state = AppLockState.open;
      return;
    }
    state = const AppLockState(covered: true, locked: true);
    if (_resumed) await unlock();
  }

  /// Shows the system prompt (also from the lock screen's button).
  Future<void> unlock() async {
    if (!state.locked || state.prompting) return;
    state = const AppLockState(covered: true, locked: true, prompting: true);
    final l = lookupL10n(ref.read(localeProvider));
    final result = await ref.read(deviceLockProvider).unlock(
          UnlockTexts(reason: l.appLockReason, title: l.appLockPromptTitle, hint: l.appLockPromptHint, cancel: l.cancel),
        );
    _awaySince = null; // time spent in the prompt is not an absence
    state = switch (result) {
      UnlockResult.unlocked || UnlockResult.noDeviceLock => AppLockState.open,
      UnlockResult.failed => const AppLockState(covered: true, locked: true, failed: true),
    };
  }
}

final appLockProvider = NotifierProvider<AppLockController, AppLockState>(AppLockController.new);

/// Wraps the rep app: hides it behind the lock screen while locked and feeds the app's lifecycle to the lock.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    final lock = ref.read(appLockProvider.notifier);
    _life = AppLifecycleListener(onHide: lock.backgrounded, onShow: lock.foregrounded, onResume: lock.resumed);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    ref.listen(appLockProvider, (prev, next) {
      if (next.covered && !(prev?.covered ?? false)) FocusManager.instance.primaryFocus?.unfocus(); // no keyboard over the lock
    });
    return Stack(fit: StackFit.expand, children: [
      ExcludeFocus(
        excluding: lock.covered,
        child: Offstage(offstage: lock.covered, child: TickerMode(enabled: !lock.covered, child: widget.child)),
      ),
      if (lock.covered) AppLockScreen(state: lock),
    ]);
  }
}

/// Logo on ink with an unlock button; nothing of the rep's data shows behind it.
class AppLockScreen extends ConsumerWidget {
  const AppLockScreen({super.key, required this.state});

  final AppLockState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(RepTokens.margin),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Container(
                width: 224,
                height: 96,
                padding: const EdgeInsets.all(RepTokens.sm),
                decoration: repBox(),
                child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: RepTokens.xl),
            const Icon(Icons.lock_outline, size: 40, color: BrandTokens.yellow),
            const SizedBox(height: RepTokens.md),
            Text(l.appLockTitle, textAlign: TextAlign.center, style: RepText.headlineLg()),
            const SizedBox(height: RepTokens.xs),
            Text(l.appLockBody, textAlign: TextAlign.center, style: RepText.body()),
            if (state.failed) ...[
              const SizedBox(height: RepTokens.md),
              Text(l.appLockFailed, textAlign: TextAlign.center, style: RepText.label(BrandTokens.danger)),
            ],
            const SizedBox(height: RepTokens.xl),
            RepButton(
              label: l.appLockUnlock,
              icon: Icons.lock_open,
              busy: !state.locked || state.prompting,
              onPressed: () => ref.read(appLockProvider.notifier).unlock(),
            ),
          ]),
        ),
      ),
    );
  }
}
