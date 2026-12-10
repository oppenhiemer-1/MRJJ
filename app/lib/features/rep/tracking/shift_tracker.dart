import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/local/local_db.dart';
import '../../../data/local/tracking_store.dart';
import '../../../data/models.dart' show Role;
import '../../../data/providers.dart';
import '../rep_providers.dart';
import '../services/device_services.dart';
import 'track_sampler.dart';

/// Text of the Android notification shown while tracking runs.
typedef TrackingNotice = ({String title, String text, String channel});

/// The platform side of background tracking (plan section 9); tests replace it.
class TrackingSource {
  const TrackingSource();

  static const _device = MethodChannel('mrj/device');

  /// Fixes that keep coming with the screen locked: an Android foreground service, iOS background updates.
  Stream<Fix> positions(TrackingNotice notice) => Geolocator.getPositionStream(locationSettings: _settings(notice)).map(Fix.of);

  Stream<bool> serviceChanges() => Geolocator.getServiceStatusStream().map((s) => s == ServiceStatus.enabled);
  Future<bool> servicesOn() => Geolocator.isLocationServiceEnabled();
  Future<LocationPermission> permission() => Geolocator.checkPermission();
  Future<LocationPermission> requestPermission() => Geolocator.requestPermission();

  /// The second step after "When In Use", asked natively: geolocator never asks for "Always" on iOS,
  /// and on Android 11+ the background permission must be requested on its own.
  Future<void> requestAlways() => _call<void>('requestAlways');
  Future<void> openSettings() => Geolocator.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<int?> battery() => _call<int>('battery');

  /// Android 13+: lets the "shift is on" notification show. Waits for the prompt (not forever: the
  /// answer is lost if Android recreates the screen meanwhile).
  Future<void> requestNotifications() async {
    await _call<void>('requestNotifications').timeout(const Duration(seconds: 45), onTimeout: () => null);
  }

  /// Whether the phone leaves the app out of battery optimisation; true where there is no such thing.
  Future<bool> batteryExempt() async => await _call<bool>('batteryExempt') ?? true;

  /// Opens Android's "let the app always run in the background?" prompt. Does not wait for it.
  Future<void> requestBatteryExempt() => _call<void>('requestBatteryExempt');

  /// iOS: significant-location-change monitoring relaunches the app if the system ends it mid-shift.
  Future<void> significantChanges(bool on) => _call<void>('significantChanges', on);

  static Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _device.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null; // Windows preview and tests
    } on PlatformException {
      return null;
    }
  }

  static LocationSettings _settings(TrackingNotice n) {
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        // The sampler picks points; the GPS only has to report often enough for the distance rule.
        intervalDuration: const Duration(seconds: 3),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: n.title,
          notificationText: n.text,
          notificationChannelName: n.channel,
          enableWakeLock: true,
          setOngoing: true,
          // A white-on-transparent pin (res/drawable); the launcher icon showed as a white square.
          notificationIcon: const AndroidResource(name: 'ic_stat_tracking'),
          color: BrandTokens.yellow,
        ),
      );
    }
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.best,
        activityType: ActivityType.otherNavigation,
        distanceFilter: 0,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      );
    }
    return const LocationSettings(accuracy: LocationAccuracy.high);
  }
}

final trackingSourceProvider = Provider<TrackingSource>((_) => const TrackingSource());
final trackingStoreProvider = Provider<TrackingStore>((ref) => TrackingStore(ref.watch(localDbProvider)));

/// The open shift, or null (plan section 9: tracking runs only between start and end).
final openShiftProvider = StreamProvider<LocalShift?>((ref) => ref.watch(trackingStoreProvider).watchOpenShift());

/// True while a rep is signed in; tracking stops on sign-out.
final trackingAllowedProvider = Provider<bool>((ref) => ref.watch(sessionProvider.select((s) => s.value?.role == Role.rep)));

enum TrackingStatus { off, running, servicesOff, noPermission }

/// Collects track points during the open shift and records tracking events (plan section 9).
/// Kept alive from main(), so it also runs when the system starts the app in the background.
class ShiftTracker extends Notifier<TrackingStatus> {
  StreamSubscription<Fix>? _positions;
  StreamSubscription<bool>? _services;
  Timer? _tick;
  Timer? _autoEnd;
  AppLifecycleListener? _life;
  TrackSampler? _sampler;
  String? _shiftId;
  TrackingSource? _running; // kept for _stop, which runs where providers cannot be read
  var _gen = 0;
  var _permRank = -1;
  var _servicesOn = true;
  var _mocked = false;
  int? _battery;

  TrackingStore get _store => ref.read(trackingStoreProvider);
  TrackingSource get _source => ref.read(trackingSourceProvider);

  @override
  TrackingStatus build() {
    final allowed = ref.watch(trackingAllowedProvider);
    // Only the shift's id: upload flags changing on the row must not restart tracking.
    final shiftId = ref.watch(openShiftProvider.select((s) => s.value?.id));
    ref.onDispose(_stop);
    final shift = ref.read(openShiftProvider).value;
    if (!allowed || shiftId == null || shift == null) return TrackingStatus.off;
    unawaited(_start(shift, _gen));
    return TrackingStatus.running;
  }

  Future<void> _start(LocalShift shift, int gen) async {
    if (await _store.autoEndStale()) return; // the shift closes and this provider rebuilds as off
    final t = await readThresholds(ref.read(localDbProvider));
    if (gen != _gen) return;
    _shiftId = shift.id;
    _running = _source;
    _sampler = TrackSampler(
      stepM: t.trackingDistanceM,
      interval: Duration(seconds: t.trackingIntervalS.round()),
      heartbeat: Duration(seconds: (t.trackingHeartbeatMinutes * 60).round()),
      maxAccuracyM: t.trackingMaxAccuracyM,
    );
    _autoEnd = Timer(TrackingStore.autoEndOf(shift.startedAt).difference(DateTime.now()), () => unawaited(_store.autoEndStale()));
    _life = AppLifecycleListener(onResume: () => unawaited(_check(gen)));
    _services = _source.serviceChanges().listen((_) => unawaited(_check(gen)), onError: (Object _) {});
    _tick = Timer.periodic(Duration(seconds: t.trackingIntervalS.round()), (_) => unawaited(_check(gen)));
    await _source.significantChanges(true);
    await _check(gen);
  }

  /// Runs on start, every interval, on resume and when location services change: notices
  /// services turned off and permission downgrades, and (re)starts the position stream.
  Future<void> _check(int gen) async {
    final perm = await _source.permission();
    final on = await _source.servicesOn();
    final battery = await _source.battery();
    if (gen != _gen) return;
    _battery = battery ?? _battery;
    final rank = _rank(perm);
    final downgraded = _permRank >= 0 && rank < _permRank;
    final from = _permRank;
    final turnedOff = !on && _servicesOn;
    _permRank = rank;
    _servicesOn = on;
    if (downgraded) await _store.addEvent(TrackingEventKind.permissionDowngraded, detail: {'from': _rankName(from), 'to': perm.name});
    if (turnedOff) await _store.addEvent(TrackingEventKind.locationOff);
    if (gen != _gen) return;
    if (!on) {
      _cancelPositions(); // restarted once services are back
      state = TrackingStatus.servicesOff;
      return;
    }
    if (rank == 0) {
      _cancelPositions();
      state = TrackingStatus.noPermission;
      return;
    }
    if (_positions == null) _listen(gen);
    state = TrackingStatus.running;
  }

  void _listen(int gen) {
    final l = lookupL10n(ref.read(localeProvider));
    _positions = _source.positions((title: l.trackingNoticeTitle, text: l.trackingNoticeText, channel: l.trackingNoticeChannel)).listen(
      (fix) => unawaited(_onFix(fix, gen)),
      // Services switched off, permission revoked or the service refused: the next check restarts it.
      onError: (Object _) => _cancelPositions(),
      onDone: () => _positions = null,
    );
  }

  Future<void> _onFix(Fix fix, int gen) async {
    final sampler = _sampler, shiftId = _shiftId, store = _store;
    if (gen != _gen || sampler == null) return;
    final at = fix.at ?? DateTime.now();
    final newlyMocked = fix.mocked && !_mocked;
    _mocked = fix.mocked;
    final keep = sampler.take(fix, at);
    if (newlyMocked) await store.addEvent(TrackingEventKind.mockLocation, detail: {'lat': fix.lat, 'lng': fix.lng});
    if (!keep) return;
    await store.addPoint(
      shiftId: shiftId,
      at: at,
      lat: fix.lat,
      lng: fix.lng,
      accuracyM: fix.accuracyM,
      speedMps: fix.speedMps,
      batteryPct: _battery,
      mocked: fix.mocked,
    );
  }

  void _cancelPositions() {
    unawaited(_positions?.cancel());
    _positions = null;
  }

  void _stop() {
    _gen++;
    _cancelPositions();
    unawaited(_services?.cancel());
    _tick?.cancel();
    _autoEnd?.cancel();
    _life?.dispose();
    if (_running != null) unawaited(_running!.significantChanges(false));
    _running = null;
    _services = null;
    _tick = _autoEnd = null;
    _life = null;
    _sampler = null;
    _shiftId = null;
    _permRank = -1;
    _servicesOn = true;
    _mocked = false;
  }

  static int _rank(LocationPermission p) => switch (p) {
        LocationPermission.always => 2,
        LocationPermission.whileInUse => 1,
        _ => 0,
      };

  static String _rankName(int r) => const ['denied', 'whileInUse', 'always'][r];
}

final shiftTrackerProvider = NotifierProvider<ShiftTracker, TrackingStatus>(ShiftTracker.new);
