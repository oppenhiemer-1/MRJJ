// Read-only manager view on the phone (plan 11): role routing, the online-only data layer and
// one widget test per tab (Stores, Map, Reps, Summary), against a fake API.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:mrj/core/app_mode.dart';
import 'package:mrj/core/errors.dart';
import 'package:mrj/core/l10n/l10n_ext.dart';
import 'package:mrj/core/router.dart';
import 'package:mrj/core/theme/app_theme.dart';
import 'package:mrj/data/admin_api.dart';
import 'package:mrj/data/models.dart';
import 'package:mrj/data/providers.dart';
import 'package:mrj/data/session_store.dart';
import 'package:mrj/features/manager/manager_providers.dart';
import 'package:mrj/features/manager/manager_routes.dart';
import 'package:mrj/features/manager/manager_shell.dart';
import 'package:mrj/features/rep/rep_routes.dart';
import 'package:mrj/features/rep/widgets/rep_ui.dart';
import 'package:mrj/widgets/map_pins.dart';

final ar = lookupL10n(const Locale('ar'));

const supId = 'aaaaaaaa-0000-4000-8000-00000000000s';
Json userJson(String role) => {'id': role == 'rep' ? 'rep-1' : supId, 'username': role, 'full_name': 'سالم الحربي', 'role': role, 'territory_ids': ['t1']};

Json storeJson(int i, {String status = 'approved'}) => {
      'id': 'store-$i',
      'name': 'متجر $i',
      'status': status,
      'size_code': i.isEven ? 'large' : 'small',
      'category_code': 'category_a',
      'is_benchmark': i == 1,
      'territory_id': 't1',
      'territory_name_ar': 'الكرادة',
      'owner_rep_id': 'rep-1',
      'rep_name': 'فهد العتيبي',
      'lat': 33.31,
      'lng': 44.36,
      'address': 'شارع ٦٢',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'last_visit_at': i == 1 ? DateTime.now().subtract(const Duration(days: 2)).toUtc().toIso8601String() : null,
    };

LiveRep liveRep(String id, String name, {bool shift = true, bool lost = false, double? lat = 33.31, double lng = 44.37, int visits = 0, int stores = 0, DateTime? seen}) => LiveRep.fromJson({
      'rep_id': id,
      'full_name': name,
      'lat': lat,
      'lng': lat == null ? null : lng,
      'recorded_at': (seen ?? DateTime.now().subtract(const Duration(minutes: 3))).toUtc().toIso8601String(),
      'battery_pct': 64,
      'shift_id': shift ? 'shift-$id' : null,
      'signal_lost': lost,
      'visits_today': visits,
      'stores_today': stores,
      'territory_name': 'الكرادة',
    });

/// Serves 60 stores (50 per page), live reps, KPIs and lookups; records what was asked.
class FakeApi extends Fake implements AdminApi {
  final storeCalls = <({StoreFilter filter, String? cursor})>[];
  final dashboardCalls = <(DateTime, DateTime)>[];
  int liveCalls = 0;
  Object? liveError;
  Object? storesError;
  bool loggedOut = false;
  Role loginRole = Role.supervisor;
  List<LiveRep> live = [
    liveRep('r1', 'أحمد علي', lat: 33.30, lng: 44.34, visits: 4, stores: 2),
    liveRep('r2', 'باسم كريم', lat: 33.33, lng: 44.39, lost: true, seen: DateTime.now().subtract(const Duration(minutes: 25))),
    liveRep('r3', 'جاسم محمد', shift: false, lat: null),
  ];

  late final List<Json> _stores = [for (var i = 1; i <= 60; i++) storeJson(i, status: i % 3 == 0 ? 'pending' : 'approved')];

  List<Json> _match(StoreFilter f) =>
      _stores.where((s) => (f.status == null || s['status'] == f.status) && (f.q.isEmpty || '${s['name']}'.contains(f.q))).toList();

  @override
  Future<Page<StoreRow>> stores(StoreFilter f, {String sort = 'created_at', bool asc = false, String? cursor, int limit = 100}) async {
    storeCalls.add((filter: f, cursor: cursor));
    if (storesError != null) throw storesError!;
    final rows = _match(f);
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + limit).clamp(0, rows.length);
    return Page(rows.sublist(start, end).map(StoreRow.fromJson).toList(), end < rows.length ? '$end' : null);
  }

  @override
  Future<({int total, int pending})> storeCount(StoreFilter f) async => (total: _match(f).length, pending: 0);

  @override
  Future<StoreDetail> store(String id) async => StoreDetail.fromJson({
        ..._stores.firstWhere((s) => s['id'] == id),
        'business_rating': 4,
        'notes': 'ثلاجة عرض قرب المدخل',
        'contacts': [
          {'id': 'c1', 'full_name': 'خالد الدوسري', 'phone': '+9647701234567', 'role_code': 'owner', 'is_primary': true},
        ],
        'photos': [],
        'visits': [
          {
            'id': 'v1',
            'rep_name': 'فهد العتيبي',
            'check_in_at': DateTime.now().subtract(const Duration(days: 2)).toUtc().toIso8601String(),
            'check_out_at': DateTime.now().subtract(const Duration(days: 2, minutes: -18)).toUtc().toIso8601String(),
            'cooperation_level': 5,
            'summary': 'تم تأكيد الطلب الأسبوعي',
          },
        ],
      });

  @override
  Future<({List<LiveRep> reps, int lostMinutes})> liveReps() async {
    liveCalls++;
    if (liveError != null) throw liveError!;
    return (reps: live, lostMinutes: 10);
  }

  @override
  Future<List<MapPoint>> mapPoints(StoreFilter f, List<double> bbox, int zoom) async => [
        MapPoint.fromJson({'kind': 'cluster', 'lat': 33.31, 'lng': 44.36, 'count': 120}),
        MapPoint.fromJson({'kind': 'store', 'id': 'store-1', 'lat': 33.32, 'lng': 44.37, 'size_code': 'large', 'status': 'approved', 'name': 'متجر 1'}),
      ];

  @override
  Future<Json> dashboard(DateTime from, DateTime to) async {
    dashboardCalls.add((from, to));
    return {
      'kpis': {'new_stores': 12, 'prev_new_stores': 10, 'visits': 37, 'prev_visits': 40, 'active_reps': 8, 'total_reps': 10, 'pending': 5, 'new_pending': 2},
      'top_reps': [
        {'rep_id': 'r1', 'rep_name': 'أحمد علي', 'territory_name': 'الكرادة', 'visits': 9},
        {'rep_id': 'r4', 'rep_name': 'حسين جواد', 'territory_name': 'المنصور', 'visits': 7},
      ],
    };
  }

  @override
  Future<List<LookupOption>> lookups() async => [
        for (final (kind, code, label) in const [('store_size', 'large', 'كبير'), ('store_size', 'small', 'صغير'), ('store_category', 'category_a', 'سوبرماركت'), ('contact_role', 'owner', 'المالك')])
          LookupOption.fromJson({'id': code, 'kind': kind, 'code': code, 'label_ar': label, 'label_en': code}),
      ];

  @override
  Future<Map<String, num>> settings() async => {'stale_store_days': 21};

  @override
  Future<Json> login(String username, String password, String deviceId) async =>
      {'access_token': 'a', 'refresh_token': 'r-token', 'user': userJson(loginRole.name)};

  @override
  Future<void> logout(String refreshToken) async => loggedOut = true;
}

/// Session storage in memory instead of the platform keychain.
class MemStore extends SessionStore {
  final m = <String, String>{};
  @override
  Future<String?> get accessToken async => m['a'];
  @override
  Future<String?> get refreshToken async => m['r'];
  @override
  Future<void> saveTokens(String access, String refresh) async => m
    ..['a'] = access
    ..['r'] = refresh;
  @override
  Future<void> clearTokens() async => m
    ..remove('a')
    ..remove('r');
  @override
  Future<String> deviceId() async => 'device-0001';
  @override
  Future<String?> get cachedUser async => m['u'];
  @override
  Future<void> saveUser(String json) async => m['u'] = json;
}

class SignedIn extends SessionController {
  SignedIn(this.user);
  final AppUser user;
  @override
  Future<AppUser?> build() async => user;
}

class FixedLocale extends LocaleController {
  @override
  Locale build() => const Locale('ar');
}

/// The phone app as main.dart builds it, signed in as [role].
Widget phoneApp(FakeApi api, {String role = 'supervisor', String? initial}) => ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appModeProvider.overrideWithValue(AppMode.rep),
        adminApiProvider.overrideWithValue(api),
        sessionStoreProvider.overrideWithValue(MemStore()),
        sessionProvider.overrideWith(() => SignedIn(AppUser.fromJson(userJson(role)))),
        localeProvider.overrideWith(FixedLocale.new),
        if (initial != null) launchRouteProvider.overrideWithValue(initial),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('ar'),
          supportedLocales: L10n.supportedLocales,
          localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
          routerConfig: ref.watch(routerProvider),
        ),
      ),
    );

/// Only the manager routes, opened at [path].
Widget managerApp(FakeApi api, String path) {
  final root = GlobalKey<NavigatorState>();
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      adminApiProvider.overrideWithValue(api),
      sessionStoreProvider.overrideWithValue(MemStore()),
      sessionProvider.overrideWith(() => SignedIn(AppUser.fromJson(userJson('supervisor')))),
      localeProvider.overrideWith(FixedLocale.new),
    ],
    child: MaterialApp.router(
      theme: buildAppTheme(),
      locale: const Locale('ar'),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: GoRouter(navigatorKey: root, initialLocation: path, routes: managerRoutes(root)),
    ),
  );
}

Future<void> phoneSize(WidgetTester tester, {double height = 844}) async {
  tester.view
    ..physicalSize = Size(390, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<ProviderContainer> container(FakeApi api, {AppMode mode = AppMode.rep, MemStore? store}) async {
  final c = ProviderContainer(retry: (_, _) => null, overrides: [
    appModeProvider.overrideWithValue(mode),
    adminApiProvider.overrideWithValue(api),
    sessionStoreProvider.overrideWithValue(store ?? MemStore()),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    // flutter_map caches tiles under the app cache directory.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
  });

  group('role routing', () {
    test('supervisors and admins stay in the manager tabs, reps in the rep tabs', () {
      for (final role in [Role.supervisor, Role.admin]) {
        expect(phoneRoleRedirect(role, RepRoutes.home), ManagerRoutes.stores);
        expect(phoneRoleRedirect(role, Routes.login), ManagerRoutes.stores);
        expect(phoneRoleRedirect(role, RepRoutes.store('x')), ManagerRoutes.stores);
        expect(phoneRoleRedirect(role, ManagerRoutes.map), isNull);
        expect(phoneRoleRedirect(role, ManagerRoutes.store('x')), isNull);
      }
      expect(phoneRoleRedirect(Role.rep, ManagerRoutes.summary), RepRoutes.home);
      expect(phoneRoleRedirect(Role.rep, ManagerRoutes.root), RepRoutes.home);
      expect(phoneRoleRedirect(Role.rep, RepRoutes.tasks), isNull);
      expect(phoneRoleRedirect(Role.rep, '/managers-elsewhere'), isNull);
    });

    test('the phone signs supervisors in (and caches them for offline start)', () async {
      final api = FakeApi();
      final store = MemStore();
      final c = await container(api, store: store);
      await c.read(sessionProvider.future);
      await c.read(sessionProvider.notifier).login('supervisor1', 'pw');
      expect(c.read(sessionProvider).value?.role, Role.supervisor);
      expect(await store.refreshToken, 'r-token');
      expect(await store.cachedUser, contains('supervisor'));
      expect(api.loggedOut, isFalse);
    });

    test('the Windows app still refuses reps and lets supervisors in', () async {
      final api = FakeApi()..loginRole = Role.rep;
      final c = await container(api, mode: AppMode.admin);
      await c.read(sessionProvider.future);
      await expectLater(
        c.read(sessionProvider.notifier).login('rep01', 'pw'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'rep_not_allowed')),
      );
      expect(api.loggedOut, isTrue, reason: 'the refused session is closed on the server');
      expect(c.read(sessionProvider).value, isNull);

      api.loginRole = Role.supervisor;
      await c.read(sessionProvider.notifier).login('supervisor1', 'pw');
      expect(c.read(sessionProvider).value?.role, Role.supervisor);
    });

    testWidgets('a supervisor on the phone lands on the four manager tabs', (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(phoneApp(FakeApi()));
      await settle(tester);
      expect(find.byType(ManagerShell), findsOneWidget);
      for (final tab in [ar.repTabStores, ar.mgrTabMap, ar.mgrTabReps, ar.mgrTabSummary]) {
        expect(find.descendant(of: find.byType(ManagerShell), matching: find.text(tab)), findsWidgets);
      }
      expect(find.text(ar.repTabHome), findsNothing, reason: 'no rep tabs for managers');
      expect(find.text('متجر 1'), findsOneWidget);
    });

    testWidgets('a supervisor cannot open a rep screen by its path', (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(phoneApp(FakeApi(), initial: RepRoutes.tasks));
      await settle(tester);
      expect(find.byType(ManagerShell), findsOneWidget);
    });
  });

  group('data layer', () {
    test('store pages load as the list scrolls and restart when the filter changes', () async {
      final api = FakeApi();
      final c = await container(api);
      c.listen(managerStoresProvider, (_, _) {});
      var p = await c.read(managerStoresProvider.future);
      expect(p.items, hasLength(50));
      expect(p.hasMore, isTrue);

      await c.read(managerStoresProvider.notifier).loadMore();
      p = c.read(managerStoresProvider).requireValue;
      expect(p.items, hasLength(60));
      expect(p.hasMore, isFalse);
      expect(api.storeCalls.last.cursor, '50');

      c.read(managerStoreFilterProvider.notifier).toggleStatus('pending');
      p = await c.read(managerStoresProvider.future);
      expect(p.items.map((s) => s.status).toSet(), {'pending'});
      expect(p.items, hasLength(20));
      expect(api.storeCalls.last.cursor, isNull);
    });

    test('a failed next page keeps the rows already shown', () async {
      final api = FakeApi();
      final c = await container(api);
      c.listen(managerStoresProvider, (_, _) {});
      await c.read(managerStoresProvider.future);
      api.storesError = ApiException('network', 'offline');
      await c.read(managerStoresProvider.notifier).loadMore();
      final p = c.read(managerStoresProvider).requireValue;
      expect(p.items, hasLength(50));
      expect(p.moreError, isA<ApiException>());
      expect(p.hasMore, isTrue, reason: 'retry continues from the same cursor');
    });

    test('signal-lost reps sort first, then on shift, then off shift', () {
      final sorted = sortReps([
        liveRep('a', 'ج off', shift: false),
        liveRep('b', 'ب on'),
        liveRep('c', 'أ lost', lost: true),
        liveRep('d', 'أ on'),
      ]);
      expect(sorted.map((r) => r.repId), ['c', 'd', 'b', 'a']);
    });
  });

  group('tabs', () {
    testWidgets('Stores: cards, status chip filter and a read-only detail', (tester) async {
      await phoneSize(tester, height: 2400);
      final api = FakeApi();
      await tester.pumpWidget(managerApp(api, ManagerRoutes.stores));
      await settle(tester);
      expect(find.text(ar.mgrStoreCount('٦٠')), findsOneWidget);
      expect(find.text('متجر 1'), findsOneWidget);

      await tester.tap(find.widgetWithText(RepChip, ar.statusPending));
      await settle(tester);
      expect(api.storeCalls.last.filter.status, 'pending');
      expect(find.text(ar.mgrStoreCount('٢٠')), findsOneWidget);
      expect(find.text('متجر 1'), findsNothing);
      expect(find.text('متجر 3'), findsOneWidget);

      await tester.tap(find.text('متجر 3'));
      await settle(tester);
      expect(find.text('خالد الدوسري'), findsOneWidget);
      expect(find.text(ar.repLastVisitSummary), findsOneWidget);
      expect(find.text(ar.repDirections), findsOneWidget);
      expect(find.text(ar.repCheckIn), findsNothing, reason: 'managers do not check in');
      expect(find.byIcon(Icons.edit), findsNothing);
    });

    testWidgets('Stores: no connection shows the offline state with retry', (tester) async {
      await phoneSize(tester);
      final api = FakeApi()..storesError = ApiException('network', 'offline');
      await tester.pumpWidget(managerApp(api, ManagerRoutes.stores));
      await settle(tester);
      expect(find.text(ar.mgrOfflineTitle), findsOneWidget);

      api.storesError = null;
      await tester.tap(find.text(ar.retry));
      await settle(tester);
      expect(find.text(ar.mgrOfflineTitle), findsNothing);
      expect(find.text('متجر 1'), findsOneWidget);
    });

    testWidgets('Map: server clusters, store pins and live reps with signal lost', (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(managerApp(FakeApi(), ManagerRoutes.map));
      await settle(tester);
      expect(find.byType(ClusterBubble), findsOneWidget);
      expect(find.byType(StorePin), findsOneWidget);
      // Two reps have a position; the third has none and is not drawn.
      expect(find.byType(RepMarker), findsNWidgets(2));
      expect(tester.widgetList<RepMarker>(find.byType(RepMarker)).where((m) => m.lost), hasLength(1));
      expect(find.text(ar.repsActiveOffline('١', '١')), findsOneWidget);

      await tester.tap(find.byWidgetPredicate((w) => w is RepMarker && w.lost));
      await settle(tester);
      expect(find.text('باسم كريم'), findsOneWidget);
      expect(find.text(ar.signalLost), findsOneWidget);

      await tester.tap(find.byType(StorePin));
      await settle(tester);
      expect(find.text('متجر 1'), findsOneWidget);
      expect(find.text(ar.repOpenStore), findsOneWidget);
    });

    testWidgets('Reps: today counts, last seen, signal lost first, search', (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(managerApp(FakeApi(), ManagerRoutes.reps));
      await settle(tester);
      final names = ['باسم كريم', 'أحمد علي', 'جاسم محمد'];
      final ys = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
      expect(ys, orderedEquals([...ys]..sort()), reason: 'signal lost, on shift, off shift');
      expect(find.text(ar.signalLost), findsOneWidget);
      expect(find.text(ar.offShift), findsOneWidget);
      expect(find.text('٤'), findsOneWidget, reason: "Ahmed's visits today");
      expect(find.textContaining(ar.neverSeen), findsNothing);

      await tester.enterText(find.byType(TextField), 'جاسم');
      await settle(tester);
      expect(find.text('أحمد علي'), findsNothing);
      expect(find.text('جاسم محمد'), findsOneWidget);
    });

    testWidgets('Reps: offline before the first load', (tester) async {
      await phoneSize(tester);
      final api = FakeApi()..liveError = ApiException('network', 'offline');
      await tester.pumpWidget(managerApp(api, ManagerRoutes.reps));
      await settle(tester);
      expect(find.text(ar.mgrOfflineTitle), findsOneWidget);
      expect(find.text(ar.mgrOfflineBody), findsOneWidget);
    });

    testWidgets('Summary: headline KPIs per period, live counts, top reps, sign out', (tester) async {
      await phoneSize(tester, height: 1400);
      final api = FakeApi();
      await tester.pumpWidget(managerApp(api, ManagerRoutes.summary));
      await settle(tester);
      expect(find.text(ar.kpiNewStores), findsOneWidget);
      expect(find.text('١٢'), findsOneWidget);
      expect(find.text('٣٧'), findsOneWidget);
      expect(find.text('٨ / ١٠'), findsOneWidget);
      expect(find.text(ar.mgrLiveNow), findsOneWidget);
      expect(find.text('حسين جواد'), findsOneWidget);
      final today = api.dashboardCalls.last;
      expect(today.$1, today.$2, reason: 'today is a one-day range');

      await tester.tap(find.text(ar.periodMonth));
      await settle(tester);
      final month = api.dashboardCalls.last;
      expect(month.$1.day, 1);
      expect(month.$2, today.$2);

      expect(find.byTooltip(ar.logout), findsOneWidget);
    });
  });
}
