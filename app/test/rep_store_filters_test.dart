// Store-list filters of the rep app (plan section 10.3): size, category, benchmark, status and
// last visit, combined with each other and with the search text.
import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/core/theme/app_theme.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/features/rep/rep_providers.dart';
import 'package:mrj/features/rep/stores_screen.dart';

final now = DateTime.now();

/// Store names say what each store is: size, category, last visit.
const all = {'large-a-fresh', 'large-b-old', 'medium-a-never', 'small-a-old', 'small-b-deleted-visit', 'large-a-15'};

Future<void> seed(LocalDb db) async {
  StoresCompanion store(String name, String size, String cat, {String status = 'approved', bool bench = false, String? address}) => StoresCompanion.insert(
        id: name,
        name: name,
        territoryId: 't1',
        address: Value(address),
        lat: 33.3,
        lng: 44.4,
        sizeCode: size,
        categoryCode: cat,
        status: Value(status),
        isBenchmark: Value(bench),
        createdAt: now,
        updatedAt: now,
      );
  VisitsCompanion visit(String id, String storeId, int daysAgo, {bool deleted = false}) => VisitsCompanion.insert(
        id: id,
        storeId: storeId,
        repId: 'rep1',
        checkInAt: now.subtract(Duration(days: daysAgo)),
        checkInLat: 33.3,
        checkInLng: 44.4,
        deletedAt: Value(deleted ? now : null),
      );
  await db.batch((b) {
    b.insertAll(db.stores, [
      store('large-a-fresh', 'large', 'category_a', bench: true),
      store('large-b-old', 'large', 'category_b'),
      store('medium-a-never', 'medium', 'category_a', status: 'pending'),
      store('small-a-old', 'small', 'category_a', address: 'Karrada, street 62'),
      store('small-b-deleted-visit', 'small', 'category_b'),
      store('large-a-15', 'large', 'category_a', status: 'pending'),
    ]);
    b.insertAll(db.visits, [
      visit('v1', 'large-a-fresh', 2),
      visit('v2', 'large-a-fresh', 60),
      visit('v3', 'large-b-old', 45),
      visit('v4', 'large-b-old', 50),
      visit('v5', 'small-a-old', 40),
      visit('v6', 'small-b-deleted-visit', 1, deleted: true),
      visit('v7', 'large-a-15', 15),
    ]);
    b.insert(db.storeContacts, StoreContactsCompanion.insert(id: 'c1', storeId: 'large-b-old', fullName: 'Ali', phone: '+9647701112233', roleCode: 'owner'));
    var i = 0;
    for (final (kind, code, ar) in const [
      ('store_size', 'large', 'كبير'),
      ('store_size', 'medium', 'متوسط'),
      ('store_size', 'small', 'صغير'),
      ('store_category', 'category_a', 'الفئة أ'),
      ('store_category', 'category_b', 'الفئة ب'),
    ]) {
      b.insert(db.lookupOptions, LookupOptionsCompanion.insert(id: 'l$i', kind: kind, code: code, labelAr: ar, labelEn: code, sortOrder: Value(i++)));
    }
  });
}

Future<LocalDb> seeded() async {
  final db = LocalDb(NativeDatabase.memory());
  addTearDown(db.close);
  await seed(db);
  return db;
}

Future<Set<String>> names(LocalDb db, StoreFilters f, {int days = 30}) async {
  final (q, _) = storeListQuery(db, f, staleDays: days, now: now);
  return {for (final r in await q.get()) r.readTable(db.stores).name};
}

/// The next list the provider emits that [ok] accepts.
Future<Set<String>> listWhere(ProviderContainer c, bool Function(Set<String>) ok) {
  final got = Completer<Set<String>>();
  final sub = c.listen(storeListProvider, (_, next) {
    final v = next.value;
    if (v != null && !got.isCompleted && ok({for (final r in v) r.store.name})) got.complete({for (final r in v) r.store.name});
  }, fireImmediately: true);
  return got.future.timeout(const Duration(seconds: 5)).whenComplete(sub.close);
}

void main() {
  test('no filter lists every store', () async {
    final db = await seeded();
    expect(await names(db, const StoreFilters()), all);
  });

  test('size and category', () async {
    final db = await seeded();
    expect(await names(db, const StoreFilters(sizeCode: 'large')), {'large-a-fresh', 'large-b-old', 'large-a-15'});
    expect(await names(db, const StoreFilters(categoryCode: 'category_b')), {'large-b-old', 'small-b-deleted-visit'});
  });

  test('last visit: recent, stale (never visited included) and never; deleted visits do not count', () async {
    final db = await seeded();
    expect(await names(db, const StoreFilters(visit: VisitFilter.recent)), {'large-a-fresh', 'large-a-15'});
    expect(await names(db, const StoreFilters(visit: VisitFilter.stale)), {'large-b-old', 'medium-a-never', 'small-a-old', 'small-b-deleted-visit'});
    expect(await names(db, const StoreFilters(visit: VisitFilter.never)), {'medium-a-never', 'small-b-deleted-visit'});
    // A shorter cut-off moves the store visited 15 days ago from recent to stale.
    expect(await names(db, const StoreFilters(visit: VisitFilter.recent), days: 10), {'large-a-fresh'});
    expect(await names(db, const StoreFilters(visit: VisitFilter.stale), days: 10), all.difference({'large-a-fresh'}));
  });

  test('filters combine with each other and with the search text', () async {
    final db = await seeded();
    expect(await names(db, const StoreFilters(sizeCode: 'large', categoryCode: 'category_a')), {'large-a-fresh', 'large-a-15'});
    expect(await names(db, const StoreFilters(sizeCode: 'large', categoryCode: 'category_a', visit: VisitFilter.recent, status: 'pending')), {'large-a-15'});
    expect(await names(db, const StoreFilters(sizeCode: 'large', categoryCode: 'category_a', benchmark: true)), {'large-a-fresh'});
    expect(await names(db, const StoreFilters(sizeCode: 'large', categoryCode: 'category_a', visit: VisitFilter.stale)), isEmpty);
    // Search by address and by contact phone, narrowed further by the chips.
    expect(await names(db, const StoreFilters(text: 'karrada', visit: VisitFilter.stale, sizeCode: 'small')), {'small-a-old'});
    expect(await names(db, const StoreFilters(text: 'karrada', sizeCode: 'large')), isEmpty);
    expect(await names(db, const StoreFilters(text: '7701112', visit: VisitFilter.stale, status: 'approved')), {'large-b-old'});
    expect(await names(db, const StoreFilters(text: '7701112', categoryCode: 'category_a')), isEmpty);
    expect(await names(db, const StoreFilters(text: 'old', visit: VisitFilter.recent)), isEmpty);
  });

  test('each row carries its latest live visit', () async {
    final db = await seeded();
    final (q, lastVisit) = storeListQuery(db, const StoreFilters(), staleDays: 30, now: now);
    final rows = {for (final r in await q.get()) r.readTable(db.stores).name: r.read(lastVisit)};
    expect(now.difference(rows['large-b-old']!).inDays, 45);
    expect(now.difference(rows['large-a-fresh']!).inDays, 2);
    expect(rows['small-b-deleted-visit'], isNull);
    expect(rows['medium-a-never'], isNull);
  });

  test('the stale cut-off is the server stale_store_days setting', () async {
    final db = await seeded();
    final c = ProviderContainer(overrides: [localDbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    c.read(storeQueryProvider.notifier).setVisit(VisitFilter.stale);

    // Until the first pull: the plan's 30 days.
    final before = await listWhere(c, (s) => s.isNotEmpty);
    expect(before, isNot(contains('large-a-15')));

    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'stale_store_days', value: 10));
    final after = await listWhere(c, (s) => s.contains('large-a-15'));
    expect(after, all.difference({'large-a-fresh'}));
  });

  test('the filtered query reaches visits and contacts through their store_id indexes', () async {
    final db = await seeded();
    final (q, _) = storeListQuery(db, const StoreFilters(text: '0770', sizeCode: 'large', categoryCode: 'category_a', visit: VisitFilter.stale), staleDays: 30);
    final sql = q.constructQuery();
    final plan = (await db.customSelect('EXPLAIN QUERY PLAN ${sql.sql}', variables: sql.introducedVariables).get()).map((r) => r.read<String>('detail')).join('\n');
    expect(plan, contains('visits_store_id'), reason: plan);
    expect(plan, contains('store_contacts_store_id'), reason: plan);
    expect(plan, isNot(contains('SCAN visits')), reason: plan);
    expect(plan, isNot(contains('SCAN store_contacts')), reason: plan);
  });

  testWidgets('a rep narrows the list with the size and last-visit pickers, and "All" clears them', (tester) async {
    late LocalDb db;
    await tester.runAsync(() async {
      db = LocalDb(NativeDatabase.memory());
      await seed(db);
    });
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [localDbProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('ar'),
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
        home: const Scaffold(body: RepStoresScreen()),
      ),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    Set<String> shown() => {for (final n in all) if (find.text(n).evaluate().isNotEmpty) n};

    await settle();
    expect(shown(), all);

    await tester.tap(find.text('كل الأحجام'));
    await settle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('كبير')));
    await settle();
    expect(shown(), {'large-a-fresh', 'large-b-old', 'large-a-15'});

    await tester.tap(find.text('أي زيارة'));
    await settle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('لم تُزر منذ ٣٠ يوم')));
    await settle();
    expect(shown(), {'large-b-old'});

    await tester.tap(find.text('الكل (٦)'));
    await settle();
    expect(shown(), all);
    expect(find.text('كل الأحجام'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => db.close());
  });
}
