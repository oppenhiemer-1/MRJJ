import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:mrj/core/errors.dart';
import 'package:mrj/data/api_client.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/tracking_store.dart';
import 'package:mrj/data/models.dart' show Json;
import 'package:mrj/data/providers.dart';
import 'package:mrj/data/session_store.dart';
import 'package:mrj/features/rep/rep_providers.dart';
import 'package:mrj/features/rep/services/device_services.dart';
import 'package:mrj/features/rep/tracking/shift_tracker.dart';
import 'package:mrj/features/rep/tracking/track_sampler.dart';

/// Stands in for the server's tracking endpoints.
class _Api extends ApiClient {
  _Api() : super(SessionStore());

  final calls = <(String, Map<String, dynamic>)>[];
  ApiException? fail;
  Future<void> Function()? during;

  @override
  Future<Json> post(String path, [Object? body, bool noAuth = false]) async {
    if (fail != null) throw fail!;
    calls.add((path, Map<String, dynamic>.from(body! as Map)));
    await during?.call();
    return {};
  }

  List<String> get paths => calls.map((c) => c.$1).toList();
}

class _FixedLocale extends LocaleController {
  @override
  Locale build() => const Locale('ar');
}

/// GPS stand-in the test drives by hand.
class _Source extends TrackingSource {
  final fixes = StreamController<Fix>.broadcast();
  final services = StreamController<bool>.broadcast();
  var perm = LocationPermission.always;
  var on = true;
  var listening = 0;
  final significant = <bool>[];

  @override
  Stream<Fix> positions(TrackingNotice notice) {
    listening++;
    return fixes.stream;
  }

  @override
  Stream<bool> serviceChanges() => services.stream;
  @override
  Future<bool> servicesOn() async => on;
  @override
  Future<LocationPermission> permission() async => perm;
  @override
  Future<int?> battery() async => 64;
  @override
  Future<void> significantChanges(bool on) async => significant.add(on);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TrackSampler', () {
    final t0 = DateTime.utc(2026, 12, 10, 8);
    TrackSampler sampler() => TrackSampler(stepM: 50, interval: const Duration(seconds: 60), heartbeat: const Duration(minutes: 5), maxAccuracyM: 100);
    // ~1 m of latitude.
    Fix at(double northM, {double acc = 5}) => Fix(33.3 + northM / 111195, 44.4, acc);

    test('drops fixes worse than the accuracy limit', () {
      final s = sampler();
      expect(s.take(at(0, acc: 101), t0), isFalse);
      expect(s.take(at(0, acc: 100), t0), isTrue);
    });

    test('keeps a point every 50 m of movement, even seconds apart', () {
      final s = sampler()..take(at(0), t0);
      expect(s.take(at(30), t0.add(const Duration(seconds: 3))), isFalse);
      expect(s.take(at(51), t0.add(const Duration(seconds: 6))), isTrue);
      expect(s.take(at(102), t0.add(const Duration(seconds: 9))), isTrue);
    });

    test('keeps a point every 60 s while moving slowly', () {
      final s = sampler()..take(at(0), t0);
      expect(s.take(at(20), t0.add(const Duration(seconds: 59))), isFalse);
      expect(s.take(at(25), t0.add(const Duration(seconds: 60))), isTrue);
    });

    test('standing still gives one heartbeat every 5 minutes; jitter is not movement', () {
      final s = sampler()..take(at(0, acc: 10), t0);
      var kept = 0;
      for (var sec = 3; sec <= 900; sec += 3) {
        if (s.take(at(sec.isEven ? 4 : -4, acc: 10), t0.add(Duration(seconds: sec)))) kept++;
      }
      expect(kept, 3); // at 5, 10 and 15 minutes
    });
  });

  group('TrackingStore', () {
    late LocalDb db;
    var now = DateTime(2026, 12, 10, 9);
    late TrackingStore store;

    setUp(() {
      db = LocalDb(NativeDatabase.memory());
      now = DateTime(2026, 12, 10, 9);
      store = TrackingStore(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('one open shift at a time, ended at 23:59 local time if left open', () async {
      final a = await store.startShift();
      expect((await store.startShift()).id, a.id);
      now = DateTime(2026, 12, 10, 23, 58);
      expect(await store.autoEndStale(), isFalse);
      now = DateTime(2026, 12, 11, 7, 30);
      expect(await store.autoEndStale(), isTrue);
      expect(await store.openShift(), isNull);
      final ended = await db.select(db.shifts).getSingle();
      expect(ended.endedAt!.toLocal(), DateTime(2026, 12, 10, 23, 59));
      expect((await store.startShift()).id, isNot(a.id));
    });

    test('keeps at most the configured days of points', () async {
      await store.addPoint(shiftId: null, at: now.subtract(const Duration(days: 8)), lat: 33, lng: 44, accuracyM: 5);
      await store.addPoint(shiftId: null, at: now.subtract(const Duration(days: 6)), lat: 33, lng: 44, accuracyM: 5, speedMps: -1);
      await store.prune(7);
      final left = await db.select(db.locationPoints).get();
      expect(left, hasLength(1));
      expect(left.single.speedMps, isNull); // iOS reports -1 for unknown speed
    });
  });

  group('TrackingUploader', () {
    late LocalDb db;
    late TrackingStore store;
    late _Api api;

    setUp(() {
      db = LocalDb(NativeDatabase.memory());
      store = TrackingStore(db);
      api = _Api();
    });
    tearDown(() => db.close());

    Future<void> points(int n, String? shift) async {
      final t0 = DateTime.now().subtract(const Duration(hours: 2));
      for (var i = 0; i < n; i++) {
        await store.addPoint(shiftId: shift, at: t0.add(Duration(seconds: i)), lat: 33 + i / 1e5, lng: 44, accuracyM: 5, batteryPct: 70);
      }
    }

    test('sends the shift, events, then points in batches of 500 and deletes what the server took', () async {
      final shift = await store.startShift();
      await points(1203, shift.id);
      await store.addEvent(TrackingEventKind.mockLocation, detail: {'lat': 33.0});
      await store.endShift();

      expect(await TrackingUploader(db, api).upload(), 1203);
      expect(api.paths, ['/shifts/start', '/shifts/${shift.id}/end', '/tracking-events', '/locations/batch', '/locations/batch', '/locations/batch']);
      expect([for (final c in api.calls.skip(3)) (c.$2['points'] as List).length], [500, 500, 203]);
      final first = (api.calls[3].$2['points'] as List).first as Map;
      expect(first['shift_id'], shift.id);
      expect(first['battery_pct'], 70);
      expect((api.calls[2].$2['events'] as List).single, containsPair('detail', {'lat': 33.0}));
      expect(await db.select(db.locationPoints).get(), isEmpty);
      expect(await db.select(db.trackingEvents).get(), isEmpty);

      // Nothing left to send: no requests at all.
      api.calls.clear();
      expect(await TrackingUploader(db, api).upload(), 0);
      expect(api.calls, isEmpty);
    });

    test('a point recorded during the upload stays for the next pass', () async {
      await points(3, null);
      api.during = () => points(1, null);
      await TrackingUploader(db, api).upload();
      expect(await db.select(db.locationPoints).get(), hasLength(1));
    });

    test('network errors keep everything; a refused batch is dropped instead of blocking the queue', () async {
      await points(10, null);
      api.fail = ApiException('network', 'offline');
      await expectLater(TrackingUploader(db, api).upload(), throwsA(isA<ApiException>()));
      expect(await db.select(db.locationPoints).get(), hasLength(10));

      api.fail = ApiException('validation', 'bad', status: 400);
      await TrackingUploader(db, api).upload();
      expect(await db.select(db.locationPoints).get(), isEmpty);
    });
  });

  group('ShiftTracker', () {
    late LocalDb db;
    late _Source source;
    late ProviderContainer c;

    setUp(() {
      db = LocalDb(NativeDatabase.memory());
      source = _Source();
      c = ProviderContainer(overrides: [
        localDbProvider.overrideWithValue(db),
        trackingSourceProvider.overrideWithValue(source),
        trackingAllowedProvider.overrideWithValue(true),
        localeProvider.overrideWith(_FixedLocale.new),
      ]);
      c.listen(shiftTrackerProvider, (_, _) {});
    });
    tearDown(() async {
      c.dispose();
      await db.close();
    });

    Fix fix(double northM, {bool mocked = false}) =>
        Fix(33.3 + northM / 111195, 44.4, 5, mocked: mocked, at: DateTime.now().add(Duration(seconds: northM.round())));

    test('collects points only during a shift and records tracking events', () async {
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.off);
      expect(source.listening, 0);

      final shift = await c.read(trackingStoreProvider).startShift();
      await _settle();
      expect(source.listening, 1);
      expect(source.significant, [true]);
      expect(c.read(shiftTrackerProvider), TrackingStatus.running);

      for (final m in <double>[0, 60, 90, 130, 200]) {
        source.fixes.add(fix(m));
      }
      await _settle();
      final pts = await db.select(db.locationPoints).get();
      expect(pts.map((p) => p.shiftId).toSet(), {shift.id});
      expect(pts, hasLength(4)); // 90 m is within 50 m of the point at 60 m
      expect(pts.first.batteryPct, 64);

      // A mocked location is recorded once, however many fixes are mocked.
      source.fixes
        ..add(fix(300, mocked: true))
        ..add(fix(400, mocked: true));
      await _settle();

      // Location services switched off, then the permission reduced.
      source.on = false;
      source.services.add(false);
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.servicesOff);
      source
        ..on = true
        ..perm = LocationPermission.whileInUse;
      source.services.add(true);
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.running);
      expect(source.listening, 2); // restarted once services were back

      final events = await db.select(db.trackingEvents).get();
      expect(events.map((e) => e.kind), [TrackingEventKind.mockLocation, TrackingEventKind.locationOff, TrackingEventKind.permissionDowngraded]);
      expect(events.last.detailJson, contains('always'));
      expect((await db.select(db.locationPoints).get()).where((p) => p.isMocked), hasLength(2));

      await c.read(trackingStoreProvider).endShift();
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.off);
      expect(source.significant, [true, false]);
      final before = (await db.select(db.locationPoints).get()).length;
      source.fixes.add(fix(1000));
      await _settle();
      expect(await db.select(db.locationPoints).get(), hasLength(before));
    });

    test('without permission the shift stays open and the card can say why', () async {
      source.perm = LocationPermission.denied;
      await c.read(trackingStoreProvider).startShift();
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.noPermission);
      expect(source.listening, 0);
    });

    test('stops on sign-out', () async {
      await c.read(trackingStoreProvider).startShift();
      await _settle();
      expect(source.listening, 1);
      c.updateOverrides([
        localDbProvider.overrideWithValue(db),
        trackingSourceProvider.overrideWithValue(source),
        trackingAllowedProvider.overrideWithValue(false),
        localeProvider.overrideWith(_FixedLocale.new),
      ]);
      await _settle();
      expect(c.read(shiftTrackerProvider), TrackingStatus.off);
      expect(source.significant.last, isFalse);
    });

    test('thresholds come from server settings', () async {
      final t = await readThresholds(db);
      expect([t.trackingDistanceM, t.trackingIntervalS, t.trackingHeartbeatMinutes, t.trackingMaxAccuracyM, t.trackingKeepDays], [50, 60, 5, 100, 7]);
    });
  });
}
