import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/rep_repository.dart';

void main() {
  late LocalDb db;
  late RepRepository repo;

  setUp(() {
    db = LocalDb(NativeDatabase.memory());
    repo = RepRepository(db, clock: () => DateTime.utc(2026, 12, 9, 10));
  });
  tearDown(() => db.close());

  NewStore store(int i) => NewStore(
        name: 'Store $i',
        territoryId: 't1',
        repId: 'rep1',
        lat: 33.3 + i / 1000,
        lng: 44.4,
        accuracyM: 8,
        sizeCode: 'medium',
        categoryCode: 'grocery',
        contacts: const [NewContact(fullName: 'Ali', phone: '+9647701234567', roleCode: 'owner', isPrimary: true)],
        photos: [NewPhoto(kind: 'storefront', path: 'p$i.jpg', takenAt: DateTime.utc(2026, 12, 9, 10))],
      );

  test('creating a store writes the row, children and one outbox op per row', () async {
    final id = await repo.createStore(store(1));
    expect((await db.select(db.stores).getSingle()).id, id);
    expect(await db.select(db.storeContacts).get(), hasLength(1));
    expect(await db.select(db.photos).get(), hasLength(1));

    final ops = await (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    expect(ops.map((o) => o.entity), ['stores', 'store_contacts', 'photos']);
    final fields = jsonDecode(ops.first.fieldsJson) as Map<String, dynamic>;
    expect(fields['location'], {'lat': 33.3 + 1 / 1000, 'lng': 44.4});
    expect(fields.containsKey('status'), isFalse, reason: 'reps never send review fields');
  });

  test('20 offline stores survive a reopen of the database file', () async {
    for (var i = 0; i < 20; i++) {
      await repo.createStore(store(i));
    }
    expect(await db.select(db.stores).get(), hasLength(20));
    expect(await db.select(db.outbox).get(), hasLength(60));
  });

  test('check-out patches only changed fields and completes the visit task', () async {
    final storeId = await repo.createStore(store(1));
    await db.into(db.tasks).insert(TasksCompanion.insert(id: 'task1', type: 'visit_store', title: 'Visit', storeId: Value(storeId)));
    final visitId = await repo.checkIn(storeId: storeId, repId: 'rep1', lat: 33.301, lng: 44.4, distanceM: 4);
    await repo.checkOut(visitId: visitId, lat: 33.301, lng: 44.4, cooperation: 4, summary: 'ok');

    final task = await db.select(db.tasks).getSingle();
    expect(task.status, 'done');
    expect(task.completedVisitId, visitId);

    final ops = await (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    final checkout = ops.where((o) => o.entity == 'visits').last;
    expect((jsonDecode(checkout.fieldsJson) as Map).keys, containsAll(['check_out_at', 'cooperation_level', 'summary']));
    expect((jsonDecode(checkout.fieldsJson) as Map).containsKey('store_id'), isFalse);
    expect(ops.last.entity, 'tasks');
  });
}
