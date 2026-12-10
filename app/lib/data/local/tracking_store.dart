import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../api_client.dart';
import 'local_db.dart';
import 'rep_repository.dart' show newId;

/// Event kinds the server accepts at /tracking-events (plan section 9).
abstract final class TrackingEventKind {
  static const locationOff = 'location_off';
  static const permissionDowngraded = 'permission_downgraded';
  static const mockLocation = 'mock_location';
}

/// Local side of shifts and tracking: every write lands in the phone's database first.
class TrackingStore {
  TrackingStore(this.db, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final LocalDb db;
  final DateTime Function() _now;

  SimpleSelectStatement<$ShiftsTable, LocalShift> _open() => db.select(db.shifts)
    ..where((s) => s.endedAt.isNull())
    ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
    ..limit(1);

  Stream<LocalShift?> watchOpenShift() => _open().watchSingleOrNull();
  Future<LocalShift?> openShift() => _open().getSingleOrNull();

  /// Starts a shift, or returns the one already open.
  Future<LocalShift> startShift() => db.transaction(() async {
        final open = await openShift();
        if (open != null) return open;
        final id = newId();
        await db.into(db.shifts).insert(ShiftsCompanion.insert(id: id, startedAt: _now().toUtc()));
        return (await openShift())!;
      });

  Future<void> endShift({DateTime? at}) =>
      (db.update(db.shifts)..where((s) => s.endedAt.isNull())).write(ShiftsCompanion(endedAt: Value((at ?? _now()).toUtc())));

  /// 23:59 local time on the day [startedAt] falls in: a shift still open then is ended (plan section 9).
  static DateTime autoEndOf(DateTime startedAt) {
    final l = startedAt.toLocal();
    return DateTime(l.year, l.month, l.day, 23, 59);
  }

  /// Ends the open shift at 23:59 of its start day once that time has passed. True when it did.
  Future<bool> autoEndStale() async {
    final open = await openShift();
    if (open == null) return false;
    final limit = autoEndOf(open.startedAt);
    if (_now().isBefore(limit)) return false;
    await endShift(at: limit);
    return true;
  }

  Future<void> addPoint({
    required String? shiftId,
    required DateTime at,
    required double lat,
    required double lng,
    required double accuracyM,
    double? speedMps,
    int? batteryPct,
    bool mocked = false,
  }) =>
      db.into(db.locationPoints).insert(LocationPointsCompanion.insert(
            id: newId(),
            shiftId: Value(shiftId),
            recordedAt: at.toUtc(),
            lat: lat,
            lng: lng,
            accuracyM: Value(accuracyM),
            speedMps: Value(speedMps == null || speedMps < 0 ? null : speedMps),
            batteryPct: Value(batteryPct),
            isMocked: Value(mocked),
          ));

  Future<void> addEvent(String kind, {Map<String, Object?>? detail}) => db.into(db.trackingEvents).insert(TrackingEventsCompanion.insert(
        id: newId(),
        kind: kind,
        occurredAt: _now().toUtc(),
        detailJson: Value(detail == null ? null : jsonEncode(detail)),
      ));

  /// Keeps at most [keepDays] of points and finished shifts on the phone (plan section 9).
  Future<void> prune(int keepDays) async {
    final cutoff = _now().toUtc().subtract(Duration(days: keepDays));
    await (db.delete(db.locationPoints)..where((p) => p.recordedAt.isSmallerThanValue(cutoff))).go();
    await (db.delete(db.trackingEvents)..where((e) => e.occurredAt.isSmallerThanValue(cutoff))).go();
    await (db.delete(db.shifts)..where((s) => s.endSent.equals(true) & s.endedAt.isSmallerThanValue(cutoff))).go();
  }
}

/// Uploads shifts, tracking events, then location points in batches (plan section 9). Local rows are
/// deleted, or marked sent, only after the server confirms them.
class TrackingUploader {
  TrackingUploader(this.db, this.api);

  final LocalDb db;
  final ApiClient api;

  /// Server limits for one request (plan section 7).
  static const pointBatch = 500;
  static const eventBatch = 100;

  /// Points sent this pass.
  Future<int> upload() async {
    await _shifts();
    await _events();
    return _points();
  }

  /// A 4xx answer (other than an expired session or rate limit) will never succeed: the row is
  /// dropped so it cannot block everything queued behind it. Network and server errors are retried.
  static bool _permanent(ApiException e) {
    final s = e.status;
    return s != null && s >= 400 && s < 500 && s != 401 && s != 408 && s != 429;
  }

  Future<void> _send(String path, Map<String, Object?> body) async {
    try {
      await api.post(path, body);
    } on ApiException catch (e) {
      if (!_permanent(e)) rethrow;
    }
  }

  Future<void> _shifts() async {
    final todo = await (db.select(db.shifts)
          ..where((s) => s.startSent.equals(false) | (s.endedAt.isNotNull() & s.endSent.equals(false)))
          ..orderBy([(s) => OrderingTerm.asc(s.startedAt)]))
        .get();
    for (final s in todo) {
      if (!s.startSent) {
        await _send('/shifts/start', {'id': s.id, 'started_at': s.startedAt.toUtc().toIso8601String()});
        await (db.update(db.shifts)..where((x) => x.id.equals(s.id))).write(const ShiftsCompanion(startSent: Value(true)));
      }
      if (s.endedAt != null && !s.endSent) {
        await _send('/shifts/${s.id}/end', {'ended_at': s.endedAt!.toUtc().toIso8601String()});
        await (db.update(db.shifts)..where((x) => x.id.equals(s.id))).write(const ShiftsCompanion(endSent: Value(true)));
      }
    }
  }

  Future<void> _events() async {
    for (;;) {
      final batch = await (db.select(db.trackingEvents)
            ..orderBy([(e) => OrderingTerm.asc(e.occurredAt)])
            ..limit(eventBatch))
          .get();
      if (batch.isEmpty) return;
      await _send('/tracking-events', {
        'events': [
          for (final e in batch)
            {
              'id': e.id,
              'kind': e.kind,
              'occurred_at': e.occurredAt.toUtc().toIso8601String(),
              if (e.detailJson != null) 'detail': jsonDecode(e.detailJson!),
            }
        ]
      });
      await (db.delete(db.trackingEvents)..where((e) => e.id.isIn(batch.map((b) => b.id)))).go();
      if (batch.length < eventBatch) return;
    }
  }

  Future<int> _points() async {
    var sent = 0;
    for (;;) {
      final batch = await (db.select(db.locationPoints)
            ..orderBy([(p) => OrderingTerm.asc(p.recordedAt)])
            ..limit(pointBatch))
          .get();
      if (batch.isEmpty) return sent;
      await _send('/locations/batch', {
        'points': [
          for (final p in batch)
            {
              'id': p.id,
              'shift_id': p.shiftId,
              'recorded_at': p.recordedAt.toUtc().toIso8601String(),
              'lat': p.lat,
              'lng': p.lng,
              'accuracy_m': p.accuracyM,
              'speed_mps': p.speedMps,
              'battery_pct': p.batteryPct,
              'is_mocked': p.isMocked,
            }
        ]
      });
      // Points recorded while the request was in flight are not in [batch] and stay queued.
      await (db.delete(db.locationPoints)..where((p) => p.id.isIn(batch.map((b) => b.id)))).go();
      sent += batch.length;
      if (batch.length < pointBatch) return sent;
    }
  }
}
