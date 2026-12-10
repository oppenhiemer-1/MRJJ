import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'local_db.dart';

const _uuid = Uuid();
String newId() => _uuid.v4();

/// What the rep has typed on an open visit. It lives in the local key-value table, so leaving the
/// visit screen (or the app being killed) before check-out loses nothing.
class VisitDraft {
  const VisitDraft({this.cooperation, this.summary = ''});

  final int? cooperation;
  final String summary;

  bool get isEmpty => cooperation == null && summary.trim().isEmpty;

  static String key(String visitId) => 'visit.draft.$visitId';

  String encode() => jsonEncode({'c': cooperation, 's': summary});

  static VisitDraft? decode(String? raw) {
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return VisitDraft(cooperation: m['c'] as int?, summary: m['s'] as String? ?? '');
    } on Object {
      return null;
    }
  }
}

/// Every rep write goes through here: one transaction updates the local row and appends an
/// outbox op holding only the changed fields (plan section 8). Nothing here touches the network.
class RepRepository {
  RepRepository(this.db, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final LocalDb db;
  final DateTime Function() _now;

  Future<void> _enqueue(String table, String rowId, Map<String, Object?> fields, DateTime at, {String action = 'upsert'}) =>
      db.into(db.outbox).insert(OutboxCompanion.insert(
            opId: newId(),
            entity: table,
            rowId: rowId,
            action: action,
            fieldsJson: jsonEncode(fields),
            clientUpdatedAt: at.toUtc(),
          ));

  static Map<String, double> _ll(double lat, double lng) => {'lat': lat, 'lng': lng};

  // ---------------------------------------------------------------- stores

  /// Saves a new store with its contacts and photos as `pending` (plan 10.4).
  Future<String> createStore(NewStore s) {
    final id = newId();
    final at = _now();
    return db.transaction(() async {
      await db.into(db.stores).insert(StoresCompanion.insert(
            id: id,
            name: s.name,
            territoryId: s.territoryId,
            address: Value(s.address),
            lat: s.lat,
            lng: s.lng,
            gpsAccuracyM: Value(s.accuracyM),
            locationAdjustedManually: Value(s.adjustedManually),
            sizeCode: s.sizeCode,
            categoryCode: s.categoryCode,
            hasWarehouse: Value(s.hasWarehouse),
            isBenchmark: Value(s.isBenchmark),
            businessRating: Value(s.rating),
            notes: Value(s.notes),
            ownerRepId: Value(s.repId),
            createdAt: at,
            updatedAt: at,
          ));
      await _enqueue('stores', id, {
        'name': s.name,
        'territory_id': s.territoryId,
        'address': s.address,
        'location': _ll(s.lat, s.lng),
        'gps_accuracy_m': s.accuracyM,
        'location_adjusted_manually': s.adjustedManually,
        'size_code': s.sizeCode,
        'category_code': s.categoryCode,
        'has_warehouse': s.hasWarehouse,
        'is_benchmark': s.isBenchmark,
        'business_rating': s.rating,
        'notes': s.notes,
        'owner_rep_id': s.repId,
      }, at);
      for (final c in s.contacts) {
        await _addContact(id, c, at);
      }
      for (final p in s.photos) {
        await _addPhoto(id, null, p, at);
      }
      return id;
    });
  }

  Future<void> _addContact(String storeId, NewContact c, DateTime at) async {
    final id = newId();
    await db.into(db.storeContacts).insert(StoreContactsCompanion.insert(
          id: id,
          storeId: storeId,
          fullName: c.fullName,
          phone: c.phone,
          roleCode: c.roleCode,
          isPrimary: Value(c.isPrimary),
        ));
    await _enqueue('store_contacts', id,
        {'store_id': storeId, 'full_name': c.fullName, 'phone': c.phone, 'role_code': c.roleCode, 'is_primary': c.isPrimary}, at);
  }

  Future<String> _addPhoto(String storeId, String? visitId, NewPhoto p, DateTime at) async {
    final id = newId();
    await db.into(db.photos).insert(PhotosCompanion.insert(
          id: id,
          storeId: storeId,
          visitId: Value(visitId),
          kind: p.kind,
          takenAt: p.takenAt,
          takenLat: Value(p.lat),
          takenLng: Value(p.lng),
          width: Value(p.width),
          height: Value(p.height),
          bytes: Value(p.bytes),
          localPath: Value(p.path),
        ));
    await _enqueue('photos', id, {
      'store_id': storeId,
      'visit_id': visitId,
      'kind': p.kind,
      'taken_at': p.takenAt.toUtc().toIso8601String(),
      'taken_location': p.lat == null || p.lng == null ? null : _ll(p.lat!, p.lng!),
      'width': p.width,
      'height': p.height,
      'bytes': p.bytes,
    }, at);
    return id;
  }

  // ---------------------------------------------------------------- visits

  /// Opens a visit (plan 10.6). The caller has already checked the distance rule.
  Future<String> checkIn({required String storeId, required String repId, required double lat, required double lng, double? accuracyM, double? distanceM}) {
    final id = newId();
    final at = _now();
    return db.transaction(() async {
      await db.into(db.visits).insert(VisitsCompanion.insert(
            id: id,
            storeId: storeId,
            repId: repId,
            checkInAt: at,
            checkInLat: lat,
            checkInLng: lng,
            checkInAccuracyM: Value(accuracyM),
            checkInDistanceM: Value(distanceM),
          ));
      await _enqueue('visits', id, {
        'store_id': storeId,
        'rep_id': repId,
        'check_in_at': at.toUtc().toIso8601String(),
        'check_in_location': _ll(lat, lng),
        'check_in_accuracy_m': accuracyM,
        'check_in_distance_m': distanceM,
      }, at);
      return id;
    });
  }

  Future<void> addVisitPhoto(String visitId, String storeId, NewPhoto p) => db.transaction(() => _addPhoto(storeId, visitId, p, _now()));

  /// Closes a visit and completes any open `visit_store` task for that store (plan 10.7).
  Future<void> checkOut({required String visitId, required double? lat, required double? lng, required int? cooperation, required String? summary}) {
    final at = _now();
    return db.transaction(() async {
      final visit = await (db.select(db.visits)..where((v) => v.id.equals(visitId))).getSingle();
      await (db.update(db.visits)..where((v) => v.id.equals(visitId))).write(VisitsCompanion(
            checkOutAt: Value(at),
            checkOutLat: Value(lat),
            checkOutLng: Value(lng),
            cooperationLevel: Value(cooperation),
            summary: Value(summary),
          ));
      await _enqueue('visits', visitId, {
        'check_out_at': at.toUtc().toIso8601String(),
        'check_out_location': lat == null || lng == null ? null : _ll(lat, lng),
        'cooperation_level': cooperation,
        'summary': summary,
      }, at);
      await setKv(VisitDraft.key(visitId), null);
      final open = await (db.select(db.tasks)
            ..where((t) => t.storeId.equals(visit.storeId) & t.type.equals('visit_store') & t.status.equals('open') & t.deletedAt.isNull()))
          .get();
      for (final t in open) {
        await (db.update(db.tasks)..where((x) => x.id.equals(t.id)))
            .write(TasksCompanion(status: const Value('done'), completedAt: Value(at), completedVisitId: Value(visitId)));
        await _enqueue('tasks', t.id, {'status': 'done', 'completed_at': at.toUtc().toIso8601String(), 'completed_visit_id': visitId}, at);
      }
    });
  }

  /// Closes visits left open longer than [hours] at check-in + hours and flags them (plan 13).
  Future<int> autoCloseStale(String repId, double hours) {
    final limit = Duration(minutes: (hours * 60).round());
    final at = _now();
    return db.transaction(() async {
      final stale = await (db.select(db.visits)
            ..where((v) => v.repId.equals(repId) & v.checkOutAt.isNull() & v.deletedAt.isNull() & v.checkInAt.isSmallerThanValue(at.subtract(limit))))
          .get();
      for (final v in stale) {
        final closeAt = v.checkInAt.add(limit);
        // Keep whatever the rep had typed on the visit screen.
        final draft = await visitDraft(v.id);
        final summary = draft?.summary.trim() ?? '';
        await (db.update(db.visits)..where((x) => x.id.equals(v.id))).write(VisitsCompanion(
              checkOutAt: Value(closeAt),
              autoClosed: const Value(true),
              cooperationLevel: draft?.cooperation == null ? const Value.absent() : Value(draft!.cooperation),
              summary: summary.isEmpty ? const Value.absent() : Value(summary),
            ));
        await _enqueue('visits', v.id, {
          'check_out_at': closeAt.toUtc().toIso8601String(),
          'auto_closed': true,
          if (draft?.cooperation != null) 'cooperation_level': draft!.cooperation,
          if (summary.isNotEmpty) 'summary': summary,
        }, at);
        await setKv(VisitDraft.key(v.id), null);
      }
      return stale.length;
    });
  }

  // ---------------------------------------------------------------- owner

  /// Clears every local table when a different rep signs in on this phone, so one rep never sees
  /// (or pushes) another's rows.
  Future<void> claimFor(String userId) async {
    if (await kv('owner.user_id') == userId) return;
    await db.transaction(() async {
      for (final t in db.allTables) {
        await db.delete(t).go();
      }
      await setKv('owner.user_id', userId);
    });
  }

  // ---------------------------------------------------------------- tasks

  Future<void> setTaskDone(String taskId, bool done) {
    final at = _now();
    return db.transaction(() async {
      await (db.update(db.tasks)..where((t) => t.id.equals(taskId)))
          .write(TasksCompanion(status: Value(done ? 'done' : 'open'), completedAt: Value(done ? at : null)));
      await _enqueue('tasks', taskId, {'status': done ? 'done' : 'open', 'completed_at': done ? at.toUtc().toIso8601String() : null}, at);
    });
  }

  // ---------------------------------------------------------------- kv

  /// The report and cooperation score typed on an open visit, kept until check-out.
  Future<VisitDraft?> visitDraft(String visitId) async => VisitDraft.decode(await kv(VisitDraft.key(visitId)));

  Future<void> saveVisitDraft(String visitId, VisitDraft draft) =>
      setKv(VisitDraft.key(visitId), draft.isEmpty ? null : draft.encode());

  Future<String?> kv(String key) async => (await (db.select(db.kv)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;
  Future<void> setKv(String key, String? value) => value == null
      ? (db.delete(db.kv)..where((k) => k.key.equals(key))).go()
      : db.into(db.kv).insertOnConflictUpdate(KvCompanion.insert(key: key, value: value));
}

class NewContact {
  const NewContact({required this.fullName, required this.phone, required this.roleCode, this.isPrimary = false});
  final String fullName;
  final String phone;
  final String roleCode;
  final bool isPrimary;
}

class NewPhoto {
  const NewPhoto({required this.kind, required this.path, required this.takenAt, this.lat, this.lng, this.width, this.height, this.bytes});
  final String kind;
  final String path;
  final DateTime takenAt;
  final double? lat;
  final double? lng;
  final int? width;
  final int? height;
  final int? bytes;
}

class NewStore {
  const NewStore({
    required this.name,
    required this.territoryId,
    required this.repId,
    required this.lat,
    required this.lng,
    required this.sizeCode,
    required this.categoryCode,
    this.address,
    this.accuracyM,
    this.adjustedManually = false,
    this.hasWarehouse = false,
    this.isBenchmark = false,
    this.rating,
    this.notes,
    this.contacts = const [],
    this.photos = const [],
  });
  final String name;
  final String territoryId;
  final String repId;
  final String? address;
  final double lat;
  final double lng;
  final double? accuracyM;
  final bool adjustedManually;
  final String sizeCode;
  final String categoryCode;
  final bool hasWarehouse;
  final bool isBenchmark;
  final int? rating;
  final String? notes;
  final List<NewContact> contacts;
  final List<NewPhoto> photos;
}
