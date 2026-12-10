// Renders every rep screen at iPhone size (390x844) with sample data and writes PNGs to
// build/rep_shots/, so the screens can be compared with the Stitch frames without a Mac.
// Run: flutter test test/rep_screens_shots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/core/theme/app_theme.dart';
import 'package:mrj/data/local/local_db.dart';
import 'package:mrj/data/local/sync_engine.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/data/providers.dart';
import 'package:mrj/features/admin/shell/version_gate.dart';
import 'package:mrj/features/rep/add_store/store_draft.dart';
import 'package:mrj/features/rep/lock/app_lock.dart';
import 'package:mrj/features/rep/login_screen.dart';
import 'package:mrj/features/rep/privacy_screen.dart';
import 'package:mrj/features/rep/rep_providers.dart';
import 'package:mrj/features/rep/rep_routes.dart';
import 'package:mrj/features/rep/services/device_services.dart';
import 'package:mrj/features/rep/tracking/shift_tracker.dart';
import 'package:mrj/features/rep/tracking/tracking_disclosure_screen.dart';

const repId = 'aaaaaaaa-0000-4000-8000-000000000001';
const terrId = 'bbbbbbbb-0000-4000-8000-000000000001';
const s1 = 'cccccccc-0000-4000-8000-000000000001';
const s2 = 'cccccccc-0000-4000-8000-000000000002';
const s3 = 'cccccccc-0000-4000-8000-000000000003';
const openVisit = 'dddddddd-0000-4000-8000-000000000009';

class _FixedLocale extends LocaleController {
  @override
  Locale build() => const Locale('ar');
}

class _IdleSync extends SyncController {
  @override
  SyncState build() => const SyncState();
}

class _IdleTracker extends ShiftTracker {
  _IdleTracker(this.status);
  final TrackingStatus status;
  @override
  TrackingStatus build() => status;
}

class _NoGps extends LocationService {
  @override
  Stream<Fix> watch() => Stream.value(const Fix(33.31520, 44.36610, 6));
  @override
  Future<Fix> current() async => const Fix(33.31520, 44.36610, 6);
}

Future<void> _seed(LocalDb db) async {
  final now = DateTime.now().toUtc();
  await db.batch((b) {
    b.insert(db.territories, TerritoriesCompanion.insert(id: terrId, nameAr: 'الكرادة', nameEn: const Value('Karrada'), governorate: 'Baghdad'));
    var i = 0;
    for (final (kind, code, ar, en) in [
      ('store_size', 'large', 'كبير', 'Large'),
      ('store_size', 'medium', 'متوسط', 'Medium'),
      ('store_size', 'small', 'صغير', 'Small'),
      ('store_category', 'category_a', 'سوبرماركت', 'Supermarket'),
      ('store_category', 'category_b', 'بقالة', 'Grocery'),
      ('store_category', 'category_c', 'محطة وقود', 'Fuel station'),
      ('contact_role', 'owner', 'المالك', 'Owner'),
      ('contact_role', 'manager', 'المدير', 'Manager'),
      ('contact_role', 'employee', 'موظف', 'Employee'),
    ]) {
      b.insert(db.lookupOptions, LookupOptionsCompanion.insert(id: 'l$i', kind: kind, code: code, labelAr: ar, labelEn: en, sortOrder: Value(i++)));
    }
    for (final (k, v) in [('store_gps_accuracy_m', 25.0), ('duplicate_radius_m', 30.0), ('checkin_radius_m', 100.0), ('pin_max_move_m', 150.0), ('visit_auto_close_hours', 4.0)]) {
      b.insert(db.settings, SettingsCompanion.insert(key: k, value: v));
    }
    StoresCompanion store(String id, String name, String addr, String size, String status, {bool bench = false, bool wh = false, int ageH = 2}) => StoresCompanion.insert(
          id: id,
          name: name,
          territoryId: terrId,
          address: Value(addr),
          lat: 33.3152 + id.hashCode % 50 / 10000,
          lng: 44.3661 + id.hashCode % 70 / 10000,
          sizeCode: size,
          categoryCode: 'category_a',
          status: Value(status),
          isBenchmark: Value(bench),
          hasWarehouse: Value(wh),
          ownerRepId: const Value(repId),
          createdAt: now.subtract(Duration(hours: ageH)),
          updatedAt: now.subtract(Duration(hours: ageH)),
        );
    b.insertAll(db.stores, [
      store(s1, 'أسواق الخليج المركزية', 'الكرادة • شارع ٦٢', 'large', 'approved', bench: true, wh: true, ageH: 1),
      store(s2, 'بقالة النور السريع', 'الكرادة داخل • قرب الجسر', 'medium', 'pending', ageH: 3),
      store(s3, 'تموينات الفجر', 'العرصات • شارع الهندية', 'small', 'rejected', ageH: 400),
    ]);
    b.insert(db.storeContacts, StoreContactsCompanion.insert(id: 'c1', storeId: s1, fullName: 'خالد الدوسري', phone: '+9647701234567', roleCode: 'owner', isPrimary: const Value(true)));
    b.insert(db.storeContacts, StoreContactsCompanion.insert(id: 'c2', storeId: s1, fullName: 'علي حسن', phone: '+9647809876543', roleCode: 'manager'));
    VisitsCompanion visit(String id, String store, int daysAgo, int mins, {int? coop, String? summary, bool open = false}) {
      final at = now.subtract(Duration(days: daysAgo, minutes: open ? 14 : 0));
      return VisitsCompanion.insert(
        id: id,
        storeId: store,
        repId: repId,
        repName: const Value('فهد العتيبي'),
        checkInAt: at,
        checkInLat: 33.3152,
        checkInLng: 44.3661,
        checkInDistanceM: const Value(12),
        checkOutAt: Value(open ? null : at.add(Duration(minutes: mins))),
        cooperationLevel: Value(coop),
        summary: Value(summary),
      );
    }

    b.insertAll(db.visits, [
      visit('v1', s1, 2, 18, coop: 5, summary: 'تم فحص ثلاجة العرض وتأكيد توفر كافة النكهات الأساسية مع طلب تعبئة أسبوعية.'),
      visit('v2', s1, 9, 14, coop: 4),
      visit('v3', s2, 5, 22, coop: 3),
      visit(openVisit, s2, 0, 0, open: true),
    ]);
    final today = now.toIso8601String().substring(0, 10);
    b.insertAll(db.tasks, [
      TasksCompanion.insert(id: 't1', type: 'update_store', title: 'تحديث بيانات بقالة النور', description: const Value('التأكد من رقم هاتف المالك وإرفاق صورة واضحة للواجهة.'), storeId: const Value(s2), priority: const Value('high'), dueDate: Value(today)),
      TasksCompanion.insert(id: 't2', type: 'visit_store', title: 'جرد ثلاجات أسواق الخليج', description: const Value('تسجيل زيارة وتقييم تعاون المشرف الجديد.'), storeId: const Value(s1), dueDate: Value(today)),
      TasksCompanion.insert(id: 't3', type: 'cover_territory', title: 'مسح ميداني لشارع ٦٢', description: const Value('إضافة ٣ نقاط بيع جديدة في النطاق الشمالي.'), priority: const Value('low')),
      TasksCompanion.insert(id: 't4', type: 'visit_store', title: 'زيارة تموينات الفجر', storeId: const Value(s3), status: const Value('done'), completedAt: Value(now)),
    ]);
    final month = '${today.substring(0, 8)}01';
    b.insertAll(db.targets, [
      TargetsCompanion.insert(id: 'g1', metric: 'new_stores', period: 'monthly', targetValue: 40, startsOn: month),
      TargetsCompanion.insert(id: 'g2', metric: 'visits', period: 'monthly', targetValue: 120, startsOn: month),
      TargetsCompanion.insert(id: 'g3', metric: 'visits', period: 'daily', targetValue: 6, startsOn: month),
      TargetsCompanion.insert(id: 'g4', metric: 'new_stores', period: 'daily', targetValue: 3, startsOn: month),
    ]);
    for (var n = 0; n < 5; n++) {
      b.insert(db.outbox, OutboxCompanion.insert(
        opId: 'op$n',
        entity: n < 2 ? 'stores' : (n < 4 ? 'visits' : 'photos'),
        rowId: 'r$n',
        action: 'upsert',
        fieldsJson: '{}',
        clientUpdatedAt: now,
        error: Value(n == 4 ? 'network: انقطاع الشبكة أثناء رفع الواجهة' : null),
      ));
    }
    b.insert(db.kv, KvCompanion.insert(key: SyncEngine.kLastSync, value: now.subtract(const Duration(minutes: 20)).toIso8601String()));
    b.insert(db.shifts, ShiftsCompanion.insert(id: 'shift1', startedAt: now.subtract(const Duration(hours: 3))));
  });
}

Future<void> _loadFonts() async {
  final cairo = FontLoader('Cairo')..addFont(rootBundle.load('assets/fonts/Cairo-Variable.ttf'));
  await cairo.load();
  // MaterialIcons ships with the Flutter SDK, next to the test runner's engine artifacts.
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/material_fonts').existsSync() && dir.parent.path != dir.path) {
    dir = dir.parent;
  }
  // The file name's case differs between SDK installs; icons are cosmetic here, so carry on without them.
  final fonts = Directory('${dir.path}/material_fonts');
  final icons = fonts.existsSync()
      ? fonts.listSync().whereType<File>().where((f) => RegExp(r'materialicons-regular\.(otf|ttf)$', caseSensitive: false).hasMatch(f.path)).firstOrNull
      : null;
  if (icons == null) return;
  final loader = FontLoader('MaterialIcons')..addFont(icons.readAsBytes().then((b) => ByteData.sublistView(b)));
  await loader.load();
}

void main() {
  late LocalDb db;
  final out = Directory('build/rep_shots')..createSync(recursive: true);

  setUpAll(() async {
    await initializeDateFormatting();
    // flutter_map caches tiles under the app cache directory.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    await _loadFonts();
  });

  Future<void> shoot(WidgetTester tester, String name, {String? path, Widget? home, String? draft, TrackingStatus tracking = TrackingStatus.running}) async {
    await tester.runAsync(() async {
      db = LocalDb(NativeDatabase.memory());
      await _seed(db);
      if (draft != null) await db.into(db.kv).insert(KvCompanion.insert(key: StoreDraft.kvKey, value: draft));
    });
    tester.view
      ..physicalSize = const Size(390 * 2, 844 * 2)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final root = GlobalKey<NavigatorState>();
    final user = AppUser.fromJson({'id': repId, 'username': 'rep01', 'full_name': 'فهد العتيبي', 'role': 'rep', 'territory_ids': [terrId]});
    final app = ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        repUserProvider.overrideWithValue(user),
        syncControllerProvider.overrideWith(_IdleSync.new),
        shiftTrackerProvider.overrideWith(() => _IdleTracker(tracking)),
        localeProvider.overrideWith(_FixedLocale.new),
        installedVersionProvider.overrideWith((_) async => '1.0.0'),
        locationServiceProvider.overrideWithValue(_NoGps()),
      ],
      child: RepaintBoundary(
        key: key,
        child: home != null
            ? MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: buildAppTheme(),
                locale: const Locale('ar'),
                supportedLocales: L10n.supportedLocales,
                localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
                home: home,
              )
            : MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: buildAppTheme(),
                locale: const Locale('ar'),
                supportedLocales: L10n.supportedLocales,
                localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
                routerConfig: GoRouter(navigatorKey: root, initialLocation: path, routes: repRoutes(root)),
              ),
      ),
    );
    await tester.pumpWidget(app);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('${out.path}/$name.png').writeAsBytes(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => db.close());
  }

  String draft(int step) => (StoreDraft()
        ..step = step
        ..name.text = 'أسواق الرافدين'
        ..territoryId = terrId
        ..fixLat = 33.3152
        ..fixLng = 44.3661
        ..fixAccuracy = 6
        ..hasWarehouse = true
        ..sizeCode = 'large'
        ..categoryCode = 'category_a'
        ..rating = 4
        ..contacts.first.name.text = 'خالد الدوسري'
        ..contacts.first.phone.text = '0770 123 4567'
        ..contacts.first.roleCode = 'owner')
      .encode();

  testWidgets('01 login', (t) => shoot(t, '01_login', home: const RepLoginScreen()));
  testWidgets('15 privacy policy', (t) => shoot(t, '15_privacy', home: const PrivacyScreen()));
  testWidgets('16 app lock', (t) => shoot(t, '16_app_lock', home: const AppLockScreen(state: AppLockState(covered: true, locked: true, failed: true))));
  testWidgets('02 home', (t) => shoot(t, '02_home', path: RepRoutes.home));
  testWidgets('03 stores', (t) => shoot(t, '03_stores', path: RepRoutes.stores));
  testWidgets('05 add store location', (t) => shoot(t, '05_add_location', path: RepRoutes.newStore, draft: draft(0)));
  testWidgets('06 add store photos', (t) => shoot(t, '06_add_photos', path: RepRoutes.newStore, draft: draft(1)));
  testWidgets('07 add store contact', (t) => shoot(t, '07_add_contact', path: RepRoutes.newStore, draft: draft(2)));
  testWidgets('08 add store classify', (t) => shoot(t, '08_add_classify', path: RepRoutes.newStore, draft: draft(3)));
  testWidgets('09 store detail', (t) => shoot(t, '09_store_detail', path: RepRoutes.store(s1)));
  testWidgets('10 visit', (t) => shoot(t, '10_visit', path: RepRoutes.visit(openVisit)));
  testWidgets('11 tasks', (t) => shoot(t, '11_tasks', path: RepRoutes.tasks));
  testWidgets('12 sync', (t) => shoot(t, '12_sync', path: RepRoutes.sync));
  testWidgets('13 home, location off', (t) => shoot(t, '13_home_location_off', path: RepRoutes.home, tracking: TrackingStatus.servicesOff));
  testWidgets('14 tracking disclosure', (t) => shoot(t, '14_tracking_disclosure', home: const TrackingDisclosureScreen()));
}
