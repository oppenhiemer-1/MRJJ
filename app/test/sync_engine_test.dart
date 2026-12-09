import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/data/api_client.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/rep_repository.dart';
import 'package:mrj/data/local/sync_engine.dart';
import 'package:mrj/data/models.dart' show Json;
import 'package:mrj/data/session_store.dart';

/// Stands in for the server: records pushed ops and serves canned pull pages.
class FakeApi extends ApiClient {
  FakeApi() : super(SessionStore());

  final pushed = <Map<String, dynamic>>[];
  final rejectOps = <String>{};
  final pages = <Map<String, dynamic>>[];
  final pullSince = <String>[];

  @override
  Future<Json> post(String path, [Object? body, bool noAuth = false]) async {
    final ops = ((body! as Map)['ops'] as List).cast<Map<String, dynamic>>();
    pushed.addAll(ops);
    return {
      'results': [
        for (final o in ops)
          rejectOps.contains(o['table'])
              ? {'op_id': o['op_id'], 'status': 'rejected', 'reason': {'code': 'forbidden', 'message': 'no'}}
              : {'op_id': o['op_id'], 'status': 'applied'},
      ],
    };
  }

  @override
  Future<Json> get(String path, {Map<String, Object?>? query, bool noAuth = false}) async {
    pullSince.add('${query!['since']}');
    return pages.isEmpty ? {'changes': <String, dynamic>{}, 'next_seq': int.parse('${query['since']}'), 'has_more': false} : pages.removeAt(0);
  }
}

const rep = 'aaaaaaaa-0000-4000-8000-000000000001';
const terr = 'bbbbbbbb-0000-4000-8000-000000000001';

void main() {
  late LocalDb db;
  late RepRepository repo;
  late FakeApi api;

  setUp(() {
    db = LocalDb(NativeDatabase.memory());
    repo = RepRepository(db);
    api = FakeApi();
  });
  tearDown(() => db.close());

  NewStore store(String name) => NewStore(
        name: name,
        territoryId: terr,
        repId: rep,
        lat: 33.3,
        lng: 44.4,
        sizeCode: 'small',
        categoryCode: 'category_a',
        contacts: const [NewContact(fullName: 'Ali', phone: '+9647701234567', roleCode: 'owner', isPrimary: true)],
      );

  test('push sends ops in order, clears applied ones and keeps rejected ones with a reason', () async {
    await repo.createStore(store('A'));
    await repo.createStore(store('B'));
    api.rejectOps.add('store_contacts');

    final r = await SyncEngine(db, api).run();

    expect(r.error, isNull);
    expect(api.pushed.map((o) => o['table']), ['stores', 'store_contacts', 'stores', 'store_contacts']);
    expect(api.pushed.first['fields']['location'], {'lat': 33.3, 'lng': 44.4});
    expect((r.pushed, r.rejected), (2, 2));
    final left = await (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    expect(left.map((o) => o.entity), ['store_contacts', 'store_contacts']);
    expect(left.first.error, 'forbidden: no');

    // Rejected ops are not re-sent until the rep taps retry.
    api.pushed.clear();
    await SyncEngine(db, api).run();
    expect(api.pushed, isEmpty);
    await SyncEngine(db, api).retryRejected();
    await SyncEngine(db, api).run();
    expect(api.pushed, hasLength(2));
  });

  test('pull pages through the cursor, maps lat/lng and keeps fields with pending local edits', () async {
    final id = await repo.createStore(store('Local name'));
    await db.delete(db.outbox).go();
    // A pending local edit of the name only.
    await db.into(db.outbox).insert(OutboxCompanion.insert(
          opId: 'pending-1',
          entity: 'stores',
          rowId: id,
          action: 'upsert',
          fieldsJson: jsonEncode({'name': 'Local name'}),
          clientUpdatedAt: DateTime.now().toUtc(),
        ));
    api.rejectOps.add('stores'); // keep the edit pending through this run
    api.pages.addAll([
      {
        'changes': {
          'stores': [
            {
              'id': id, 'name': 'Server name', 'territory_id': terr, 'location': {'lat': 33.31, 'lng': 44.41},
              'size_code': 'large', 'category_code': 'category_b', 'status': 'approved', 'has_warehouse': true,
              'is_benchmark': false, 'location_adjusted_manually': false, 'owner_rep_id': rep,
              'created_at': '2026-12-01T10:00:00Z', 'updated_at': '2026-12-09T10:00:00Z', 'deleted_at': null,
            },
          ],
          'settings': [
            {'key': 'checkin_radius_m', 'value': 80},
          ],
        },
        'next_seq': 7,
        'has_more': true,
      },
      {
        'changes': {
          'tasks': [
            {'id': 't1', 'type': 'visit_store', 'title': 'Visit', 'store_id': id, 'priority': 'high', 'due_date': '2026-12-10', 'status': 'open'},
          ],
        },
        'next_seq': 9,
        'has_more': false,
      },
    ]);

    final r = await SyncEngine(db, api).run();

    expect(r.error, isNull);
    expect(api.pullSince, ['0', '7']);
    final s = await (db.select(db.stores)..where((x) => x.id.equals(id))).getSingle();
    expect(s.name, 'Local name', reason: 'pending local field wins until it is pushed');
    expect((s.lat, s.lng, s.sizeCode, s.status, s.hasWarehouse), (33.31, 44.41, 'large', 'approved', true));
    expect((await db.select(db.settings).getSingle()).value, 80);
    expect((await db.select(db.tasks).getSingle()).dueDate, '2026-12-10');
    expect((await (db.select(db.kv)..where((k) => k.key.equals(SyncEngine.kCursor))).getSingle()).value, '9');

    // The next run continues from the stored cursor.
    api.pullSince.clear();
    await SyncEngine(db, api).run();
    expect(api.pullSince, ['9']);
  });

  test('a stale open visit is closed at check-in + limit and flagged', () async {
    final clock = DateTime.utc(2026, 12, 9, 18);
    final r = RepRepository(db, clock: () => clock);
    final v = await RepRepository(db, clock: () => clock.subtract(const Duration(hours: 5))).checkIn(storeId: 's1', repId: rep, lat: 1, lng: 2);
    expect(await r.autoCloseStale(rep, 4), 1);
    final visit = await (db.select(db.visits)..where((x) => x.id.equals(v))).getSingle();
    expect(visit.autoClosed, isTrue);
    expect(visit.checkOutAt!.toUtc(), clock.subtract(const Duration(hours: 1)));
  });
}
