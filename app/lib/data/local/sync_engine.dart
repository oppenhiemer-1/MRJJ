import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../api_client.dart';
import 'local_db.dart';
import 'tracking_store.dart';

/// Result of one sync pass, shown on the sync screen.
class SyncReport {
  const SyncReport({this.pushed = 0, this.rejected = 0, this.pulled = 0, this.uploaded = 0, this.error});
  final int pushed;
  final int rejected;
  final int pulled;
  final int uploaded;
  final Object? error;
}

/// Push, pull, photo upload, then shifts and location batches (plan section 8). Safe to call repeatedly; one pass at a time.
class SyncEngine {
  SyncEngine(this.db, this.api);

  final LocalDb db;
  final ApiClient api;
  Future<SyncReport>? _running;

  static const kCursor = 'sync.since';
  static const kLastSync = 'sync.last_ok';

  Future<SyncReport> run() => _running ??= _run().whenComplete(() => _running = null);

  Future<SyncReport> _run() async {
    var pushed = 0, rejected = 0, pulled = 0, uploaded = 0;
    try {
      (pushed, rejected) = await _push();
      pulled = await _pull();
      uploaded = await _uploadPhotos();
      await TrackingUploader(db, api).upload();
      await db.into(db.kv).insertOnConflictUpdate(KvCompanion.insert(key: kLastSync, value: DateTime.now().toUtc().toIso8601String()));
      return SyncReport(pushed: pushed, rejected: rejected, pulled: pulled, uploaded: uploaded);
    } on Object catch (e) {
      return SyncReport(pushed: pushed, rejected: rejected, pulled: pulled, uploaded: uploaded, error: e);
    }
  }

  // ------------------------------------------------------------------ push

  Future<(int, int)> _push() async {
    var pushed = 0, rejected = 0;
    for (;;) {
      final batch = await (db.select(db.outbox)
            ..where((o) => o.error.isNull())
            ..orderBy([(o) => OrderingTerm.asc(o.seq)])
            ..limit(100))
          .get();
      if (batch.isEmpty) return (pushed, rejected);
      final res = await api.post('/sync/push', {
        'ops': [
          for (final o in batch)
            {
              'op_id': o.opId,
              'table': o.entity,
              'row_id': o.rowId,
              'action': o.action,
              'fields': jsonDecode(o.fieldsJson),
              'client_updated_at': o.clientUpdatedAt.toUtc().toIso8601String(),
            }
        ]
      });
      final results = (res['results'] as List).cast<Map<String, dynamic>>();
      await db.transaction(() async {
        for (final r in results) {
          if (r['status'] == 'applied') {
            await (db.delete(db.outbox)..where((o) => o.opId.equals('${r['op_id']}'))).go();
            pushed++;
          } else {
            final reason = r['reason'] as Map?;
            await (db.update(db.outbox)..where((o) => o.opId.equals('${r['op_id']}')))
                .write(OutboxCompanion(error: Value('${reason?['code'] ?? 'rejected'}: ${reason?['message'] ?? ''}')));
            rejected++;
          }
        }
      });
    }
  }

  /// Re-queues rejected ops (sync screen "retry").
  Future<void> retryRejected() => db.update(db.outbox).write(const OutboxCompanion(error: Value(null)));

  // ------------------------------------------------------------------ pull

  Future<int> _pull() async {
    var total = 0;
    for (;;) {
      final since = int.tryParse(await _kv(kCursor) ?? '') ?? 0;
      final res = await api.get('/sync/pull', query: {'since': '$since', 'limit': '500'});
      final changes = (res['changes'] as Map).cast<String, dynamic>();
      await db.transaction(() async {
        for (final entry in changes.entries) {
          for (final row in (entry.value as List).cast<Map<String, dynamic>>()) {
            await _applyRow(entry.key, row);
            total++;
          }
        }
        await db.into(db.kv).insertOnConflictUpdate(KvCompanion.insert(key: kCursor, value: '${res['next_seq']}'));
      });
      if (res['has_more'] != true) return total;
    }
  }

  Future<String?> _kv(String key) async => (await (db.select(db.kv)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;

  /// Fields with a pending local op keep their local value (plan section 8).
  Future<Set<String>> _pendingFields(String table, String rowId) async {
    final ops = await (db.select(db.outbox)..where((o) => o.entity.equals(table) & o.rowId.equals(rowId))).get();
    return {for (final o in ops) ...(jsonDecode(o.fieldsJson) as Map).keys.cast<String>()};
  }

  Future<void> _applyRow(String table, Map<String, dynamic> row) async {
    final id = '${row['id'] ?? row['key']}';
    final skip = await _pendingFields(table, id);
    Value<T> v<T>(String field, T Function(Object?) conv) =>
        row.containsKey(field) && !skip.contains(field) ? Value(conv(row[field])) : const Value.absent();
    Value<double> lat(String field) =>
        !skip.contains(field) && row[field] is Map ? Value(_dbl((row[field] as Map)['lat'])!) : const Value.absent();
    Value<double> lng(String field) =>
        !skip.contains(field) && row[field] is Map ? Value(_dbl((row[field] as Map)['lng'])!) : const Value.absent();
    Value<double?> latN(String field) => !skip.contains(field) && row.containsKey(field)
        ? Value(row[field] is Map ? _dbl((row[field] as Map)['lat']) : null)
        : const Value.absent();
    Value<double?> lngN(String field) => !skip.contains(field) && row.containsKey(field)
        ? Value(row[field] is Map ? _dbl((row[field] as Map)['lng']) : null)
        : const Value.absent();

    switch (table) {
      case 'stores':
        await _put(db.stores, StoresCompanion(
              id: Value(id),
              name: v('name', _str),
              territoryId: v('territory_id', _str),
              address: v('address', _strN),
              lat: lat('location'),
              lng: lng('location'),
              gpsAccuracyM: v('gps_accuracy_m', _dbl),
              locationAdjustedManually: v('location_adjusted_manually', _bool),
              sizeCode: v('size_code', _str),
              categoryCode: v('category_code', _str),
              hasWarehouse: v('has_warehouse', _bool),
              isBenchmark: v('is_benchmark', _bool),
              businessRating: v('business_rating', _intN),
              notes: v('notes', _strN),
              status: v('status', _str),
              reviewNote: v('review_note', _strN),
              ownerRepId: v('owner_rep_id', _strN),
              createdAt: v('created_at', _date),
              updatedAt: v('updated_at', _date),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'store_contacts':
        await _put(db.storeContacts, StoreContactsCompanion(
              id: Value(id),
              storeId: v('store_id', _str),
              fullName: v('full_name', _str),
              phone: v('phone', _str),
              roleCode: v('role_code', _str),
              isPrimary: v('is_primary', _bool),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'visits':
        await _put(db.visits, VisitsCompanion(
              id: Value(id),
              storeId: v('store_id', _str),
              repId: v('rep_id', _str),
              repName: v('rep_name', _strN),
              checkInAt: v('check_in_at', _date),
              checkInLat: lat('check_in_location'),
              checkInLng: lng('check_in_location'),
              checkInAccuracyM: v('check_in_accuracy_m', _dbl),
              checkInDistanceM: v('check_in_distance_m', _dbl),
              checkOutAt: v('check_out_at', _dateN),
              checkOutLat: latN('check_out_location'),
              checkOutLng: lngN('check_out_location'),
              cooperationLevel: v('cooperation_level', _intN),
              summary: v('summary', _strN),
              autoClosed: v('auto_closed', _bool),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'photos':
        await _put(db.photos, PhotosCompanion(
              id: Value(id),
              storeId: v('store_id', _str),
              visitId: v('visit_id', _strN),
              kind: v('kind', _str),
              takenAt: v('taken_at', _date),
              takenLat: latN('taken_location'),
              takenLng: lngN('taken_location'),
              width: v('width', _intN),
              height: v('height', _intN),
              bytes: v('bytes', _intN),
              uploaded: row['storage_key'] != null ? const Value(true) : const Value.absent(),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'tasks':
        await _put(db.tasks, TasksCompanion(
              id: Value(id),
              type: v('type', _str),
              title: v('title', _str),
              description: v('description', _strN),
              storeId: v('store_id', _strN),
              territoryId: v('territory_id', _strN),
              priority: v('priority', _str),
              dueDate: v('due_date', _dayN),
              status: v('status', _str),
              completedAt: v('completed_at', _dateN),
              completedVisitId: v('completed_visit_id', _strN),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'targets':
        await _put(db.targets, TargetsCompanion(
              id: Value(id),
              metric: v('metric', _str),
              period: v('period', _str),
              targetValue: v('target_value', _int),
              startsOn: v('starts_on', _day),
              endsOn: v('ends_on', _dayN),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'lookup_options':
        await _put(db.lookupOptions, LookupOptionsCompanion(
              id: Value(id),
              kind: v('kind', _str),
              code: v('code', _str),
              labelAr: v('label_ar', _str),
              labelEn: v('label_en', _str),
              sortOrder: v('sort_order', _int),
              isActive: v('is_active', _bool),
            ), skip);
      case 'territories':
        await _put(db.territories, TerritoriesCompanion(
              id: Value(id),
              nameAr: v('name_ar', _str),
              nameEn: v('name_en', _strN),
              governorate: v('governorate', _str),
              deletedAt: v('deleted_at', _dateN),
            ), skip);
      case 'settings':
        await _put(db.settings, SettingsCompanion(key: Value(id), value: v('value', (o) => _dbl(o) ?? 0)), skip);
    }
  }

  /// New rows are inserted whole. A row with pending local fields already exists here and is only
  /// patched, since the companion leaves those fields out.
  Future<void> _put<T extends Table, D>(TableInfo<T, D> table, Insertable<D> row, Set<String> skip) async {
    if (skip.isEmpty) {
      await db.into(table).insertOnConflictUpdate(row);
    } else {
      await (db.update(table)..whereSamePrimaryKey(row)).write(row);
    }
  }

  // ------------------------------------------------------------------ photos

  /// Uploads photo files whose metadata the server already has, three at a time.
  Future<int> _uploadPhotos() async {
    final pendingMeta = {for (final o in await (db.select(db.outbox)..where((o) => o.entity.equals('photos'))).get()) o.rowId};
    final todo = (await (db.select(db.photos)..where((p) => p.uploaded.equals(false) & p.localPath.isNotNull())).get())
        .where((p) => !pendingMeta.contains(p.id))
        .toList();
    var done = 0;
    for (var i = 0; i < todo.length; i += 3) {
      await Future.wait(todo.skip(i).take(3).map((p) async {
        try {
          await api.upload('/photos/${p.id}/upload', p.localPath!, 'file');
          await (db.update(db.photos)..where((x) => x.id.equals(p.id))).write(const PhotosCompanion(uploaded: Value(true), uploadError: Value(null)));
          done++;
        } on ApiException catch (e) {
          await (db.update(db.photos)..where((x) => x.id.equals(p.id))).write(PhotosCompanion(uploadError: Value(e.code)));
        }
      }));
    }
    return done;
  }
}

String _str(Object? o) => '$o';
String? _strN(Object? o) => o?.toString();
bool _bool(Object? o) => o == true;
int _int(Object? o) => o is num ? o.toInt() : int.tryParse('$o') ?? 0;
int? _intN(Object? o) => o == null ? null : _int(o);
double? _dbl(Object? o) => o == null ? null : (o is num ? o.toDouble() : double.tryParse('$o'));
DateTime _date(Object? o) => DateTime.parse('$o').toUtc();
DateTime? _dateN(Object? o) => o == null ? null : DateTime.tryParse('$o')?.toUtc();
String _day(Object? o) => '$o'.substring(0, 10);
String? _dayN(Object? o) => o == null ? null : _day(o);
