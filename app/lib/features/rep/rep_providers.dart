import 'dart:async';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/local_db.dart';
import '../../data/local/rep_repository.dart';
import '../../data/local/sync_engine.dart';
import '../../data/local/tracking_store.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'services/device_services.dart';

final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb();
  ref.onDispose(db.close);
  return db;
});

final repRepositoryProvider = Provider<RepRepository>((ref) => RepRepository(ref.watch(localDbProvider)));
final syncEngineProvider = Provider<SyncEngine>((ref) => SyncEngine(ref.watch(localDbProvider), ref.watch(apiClientProvider)));
final locationServiceProvider = Provider<LocationService>((_) => LocationService());
final photoServiceProvider = Provider<PhotoService>((_) => PhotoService());

/// The signed-in rep. The rep shell is only shown once a session exists.
final repUserProvider = Provider<AppUser>((ref) => ref.watch(sessionProvider).value!);

// ------------------------------------------------------------------ reference data

final localLookupsProvider = StreamProvider<List<LocalLookup>>((ref) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.lookupOptions)
        ..where((l) => l.isActive.equals(true))
        ..orderBy([(l) => OrderingTerm.asc(l.sortOrder)]))
      .watch();
});

final localTerritoriesProvider = StreamProvider<List<LocalTerritory>>((ref) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.territories)..where((t) => t.deletedAt.isNull())).watch();
});

/// Server thresholds with the plan's defaults until the first pull (plan section 13).
class Thresholds {
  const Thresholds(this._m);
  static const defaults = Thresholds({});
  final Map<String, double> _m;
  double _v(String k, double d) => _m[k] ?? d;
  double get storeAccuracyM => _v('store_gps_accuracy_m', 25);
  double get duplicateRadiusM => _v('duplicate_radius_m', 30);
  double get checkinRadiusM => _v('checkin_radius_m', 100);
  double get pinMaxMoveM => _v('pin_max_move_m', 150);
  double get visitAutoCloseHours => _v('visit_auto_close_hours', 4);
  int get staleStoreDays => _v('stale_store_days', 30).round();
  double get trackingDistanceM => _v('tracking_distance_m', 50);
  double get trackingIntervalS => _v('tracking_interval_s', 60);
  double get trackingHeartbeatMinutes => _v('tracking_heartbeat_minutes', 5);
  double get trackingMaxAccuracyM => _v('tracking_min_accuracy_m', 100);
  double get trackingKeepDays => _v('tracking_keep_days', 7);
}

Thresholds _thresholdsOf(List<LocalSetting> rows) => Thresholds({for (final r in rows) r.key: r.value});

/// Live thresholds for screens that watch them.
final thresholdsProvider = StreamProvider<Thresholds>((ref) {
  final db = ref.watch(localDbProvider);
  return db.select(db.settings).watch().map(_thresholdsOf);
});

/// One-shot read for actions. Not `ref.read(thresholdsProvider.future)`: Riverpod 3 pauses a
/// provider nobody listens to, so that future never completes (it froze sync on the phone).
Future<Thresholds> readThresholds(LocalDb db) async => _thresholdsOf(await db.select(db.settings).get());

extension LocalLookupList on List<LocalLookup> {
  List<LocalLookup> ofKind(String kind) => where((l) => l.kind == kind).toList();
  String label(String kind, String code, bool ar) {
    for (final l in this) {
      if (l.kind == kind && l.code == code) return ar ? l.labelAr : l.labelEn;
    }
    return code;
  }
}

// ------------------------------------------------------------------ stores

/// Last-visit filter of the store list. N is the server's `stale_store_days` (plan section 13).
enum VisitFilter {
  any,

  /// Visited in the last N days.
  recent,

  /// Not visited in the last N days, never-visited stores included (as the admin's stale filter).
  stale,

  /// Never visited.
  never,
}

class StoreRow {
  const StoreRow(this.store, this.lastVisit);
  final LocalStore store;
  final DateTime? lastVisit;
}

/// What the rep narrowed the store list to (plan section 10.3). Every set field narrows it, and
/// they all combine with each other and with the search text.
class StoreFilters {
  const StoreFilters({this.text = '', this.status, this.benchmark = false, this.sizeCode, this.categoryCode, this.visit = VisitFilter.any});

  final String text;
  final String? status;
  final bool benchmark;
  final String? sizeCode;
  final String? categoryCode;
  final VisitFilter visit;

  /// Any filter besides the search text.
  bool get narrowed => status != null || benchmark || sizeCode != null || categoryCode != null || visit != VisitFilter.any;

  StoreFilters copyWith({
    String? text,
    String? Function()? status,
    bool? benchmark,
    String? Function()? sizeCode,
    String? Function()? categoryCode,
    VisitFilter? visit,
  }) =>
      StoreFilters(
        text: text ?? this.text,
        status: status != null ? status() : this.status,
        benchmark: benchmark ?? this.benchmark,
        sizeCode: sizeCode != null ? sizeCode() : this.sizeCode,
        categoryCode: categoryCode != null ? categoryCode() : this.categoryCode,
        visit: visit ?? this.visit,
      );
}

final storeQueryProvider = NotifierProvider<StoreQuery, StoreFilters>(StoreQuery.new);

class StoreQuery extends Notifier<StoreFilters> {
  @override
  StoreFilters build() => const StoreFilters();
  void setText(String q) => state = state.copyWith(text: q);

  /// Tapping the selected status again clears it.
  void toggleStatus(String s) => state = state.copyWith(status: () => state.status == s ? null : s);
  void toggleBenchmark() => state = state.copyWith(benchmark: !state.benchmark);
  void setSize(String? code) => state = state.copyWith(sizeCode: () => code);
  void setCategory(String? code) => state = state.copyWith(categoryCode: () => code);
  void setVisit(VisitFilter v) => state = state.copyWith(visit: v);

  /// Drops every filter but keeps the search text.
  void clearFilters() => state = StoreFilters(text: state.text);
}

/// The store list query: newest first, at most 500, each store with its last visit (the second
/// value; read it from the rows). [staleDays] back from [now] is the "recent" / "stale" cut-off.
/// Visits are reached through the `visits_store_id` index, so thousands of stores stay cheap.
(JoinedSelectStatement<HasResultSet, dynamic>, Expression<DateTime>) storeListQuery(LocalDb db, StoreFilters f,
    {required int staleDays, DateTime? now}) {
  final lastVisit = db.visits.checkInAt.max();
  final cutoff = (now ?? DateTime.now()).subtract(Duration(days: staleDays));
  final query = db.select(db.stores).join([
    leftOuterJoin(db.visits, db.visits.storeId.equalsExp(db.stores.id) & db.visits.deletedAt.isNull(), useColumns: false),
  ])
    ..addColumns([lastVisit])
    ..where(db.stores.deletedAt.isNull())
    ..groupBy([db.stores.id], having: switch (f.visit) {
      VisitFilter.any => null,
      VisitFilter.recent => lastVisit.isBiggerOrEqualValue(cutoff),
      VisitFilter.stale => lastVisit.isNull() | lastVisit.isSmallerThanValue(cutoff),
      VisitFilter.never => lastVisit.isNull(),
    })
    ..orderBy([OrderingTerm.desc(db.stores.updatedAt)])
    ..limit(500);
  final text = f.text.trim();
  if (text.isNotEmpty) {
    final like = '%$text%';
    query.where(db.stores.name.like(like) |
        db.stores.address.like(like) |
        existsQuery(db.selectOnly(db.storeContacts)
          ..addColumns([db.storeContacts.id])
          ..where(db.storeContacts.storeId.equalsExp(db.stores.id) & db.storeContacts.phone.like(like))));
  }
  if (f.status != null) query.where(db.stores.status.equals(f.status!));
  if (f.benchmark) query.where(db.stores.isBenchmark.equals(true));
  if (f.sizeCode != null) query.where(db.stores.sizeCode.equals(f.sizeCode!));
  if (f.categoryCode != null) query.where(db.stores.categoryCode.equals(f.categoryCode!));
  return (query, lastVisit);
}

/// Store list with each store's last visit, narrowed by [storeQueryProvider].
final storeListProvider = StreamProvider<List<StoreRow>>((ref) {
  final db = ref.watch(localDbProvider);
  final f = ref.watch(storeQueryProvider);
  final days = ref.watch(thresholdsProvider.select((t) => (t.value ?? Thresholds.defaults).staleStoreDays));
  final (query, lastVisit) = storeListQuery(db, f, staleDays: days);
  return query.watch().map((rows) => [for (final r in rows) StoreRow(r.readTable(db.stores), r.read(lastVisit))]);
});

/// Map pins: the stores nearest a (lat, lng) centre. Not the list above: its search, filter and
/// 500-row cap left most of a territory's thousands of stores off the map.
final mapStoresProvider = StreamProvider.autoDispose.family<List<LocalStore>, (double, double)>((ref, centre) {
  final db = ref.watch(localDbProvider);
  final (lat, lng) = centre;
  final dLat = db.stores.lat - Variable(lat);
  final dLng = (db.stores.lng - Variable(lng)) * Variable(math.cos(lat * math.pi / 180));
  return (db.select(db.stores)
        ..where((s) => s.deletedAt.isNull())
        ..orderBy([(_) => OrderingTerm.asc(dLat * dLat + dLng * dLng)])
        ..limit(400))
      .watch();
});

final storeCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(localDbProvider);
  final count = db.stores.id.count();
  return (db.selectOnly(db.stores)
        ..addColumns([count])
        ..where(db.stores.deletedAt.isNull()))
      .watchSingle()
      .map((r) => r.read(count) ?? 0);
});

final storeProvider = StreamProvider.family<LocalStore?, String>((ref, id) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.stores)..where((s) => s.id.equals(id))).watchSingleOrNull();
});

final storeContactsProvider = StreamProvider.family<List<LocalContact>, String>((ref, storeId) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.storeContacts)
        ..where((c) => c.storeId.equals(storeId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.desc(c.isPrimary)]))
      .watch();
});

final storeVisitsProvider = StreamProvider.family<List<LocalVisit>, String>((ref, storeId) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.visits)
        ..where((v) => v.storeId.equals(storeId) & v.deletedAt.isNull())
        ..orderBy([(v) => OrderingTerm.desc(v.checkInAt)])
        ..limit(30))
      .watch();
});

final storePhotosProvider = StreamProvider.family<List<LocalPhoto>, String>((ref, storeId) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.photos)
        ..where((p) => p.storeId.equals(storeId) & p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.desc(p.takenAt)]))
      .watch();
});

/// Stores near a point, for the duplicate warning at save time (plan section 13).
Future<List<LocalStore>> nearbyStores(LocalDb db, double lat, double lng, double radiusM) async {
  final dLat = radiusM / 111320;
  final rows = await (db.select(db.stores)
        ..where((s) => s.deletedAt.isNull() & s.lat.isBetweenValues(lat - dLat, lat + dLat) & s.lng.isBetweenValues(lng - dLat * 1.3, lng + dLat * 1.3)))
      .get();
  return rows.where((s) => distanceM(lat, lng, s.lat, s.lng) <= radiusM).toList();
}

// ------------------------------------------------------------------ visits, tasks, targets

final openVisitProvider = StreamProvider<LocalVisit?>((ref) {
  final db = ref.watch(localDbProvider);
  final rep = ref.watch(repUserProvider).id;
  return (db.select(db.visits)
        ..where((v) => v.repId.equals(rep) & v.checkOutAt.isNull() & v.deletedAt.isNull())
        ..limit(1))
      .watchSingleOrNull();
});

final visitProvider = StreamProvider.family<LocalVisit?, String>((ref, id) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.visits)..where((v) => v.id.equals(id))).watchSingleOrNull();
});

final tasksProvider = StreamProvider<List<LocalTask>>((ref) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.tasks)
        ..where((t) => t.deletedAt.isNull() & t.status.isNotValue('cancelled'))
        ..orderBy([(t) => OrderingTerm.asc(t.dueDate, nulls: NullsOrder.last)]))
      .watch();
});

final storeNamesProvider = StreamProvider<Map<String, LocalStore>>((ref) {
  final db = ref.watch(localDbProvider);
  final ids = db.selectOnly(db.tasks)..addColumns([db.tasks.storeId]);
  return (db.select(db.stores)..where((s) => s.id.isInQuery(ids))).watch().map((rows) => {for (final s in rows) s.id: s});
});

class TodayCounts {
  const TodayCounts(this.stores, this.visits);
  final int stores;
  final int visits;
}

DateTime _startOfDay(DateTime now) => DateTime(now.year, now.month, now.day);

final todayCountsProvider = StreamProvider<TodayCounts>((ref) {
  final db = ref.watch(localDbProvider);
  final rep = ref.watch(repUserProvider).id;
  final since = _startOfDay(DateTime.now());
  final stores = db.stores.id.count();
  final visits = db.visits.id.count();
  final s = (db.selectOnly(db.stores)
        ..addColumns([stores])
        ..where(db.stores.ownerRepId.equals(rep) & db.stores.createdAt.isBiggerOrEqualValue(since) & db.stores.deletedAt.isNull()))
      .watchSingle()
      .map((r) => r.read(stores) ?? 0);
  final v = (db.selectOnly(db.visits)
        ..addColumns([visits])
        ..where(db.visits.repId.equals(rep) & db.visits.checkInAt.isBiggerOrEqualValue(since) & db.visits.deletedAt.isNull()))
      .watchSingle()
      .map((r) => r.read(visits) ?? 0);
  return _combine(s, v, TodayCounts.new);
});

class TargetProgress {
  const TargetProgress(this.target, this.achieved);
  final LocalTarget target;
  final int achieved;
}

/// Active targets with what the rep achieved in the current period, counted from local rows.
final targetProgressProvider = StreamProvider<List<TargetProgress>>((ref) {
  final db = ref.watch(localDbProvider);
  final rep = ref.watch(repUserProvider).id;
  final today = DateTime.now();
  final iso = today.toIso8601String().substring(0, 10);
  final targets = (db.select(db.targets)
        ..where((t) => t.deletedAt.isNull() & t.startsOn.isSmallerOrEqualValue(iso) & (t.endsOn.isNull() | t.endsOn.isBiggerOrEqualValue(iso))))
      .watch();
  final activity = db.customSelect(
    'select (select count(*) from stores where owner_rep_id = ?1 and deleted_at is null and created_at >= ?2) as s_month, '
    '(select count(*) from visits where rep_id = ?1 and deleted_at is null and check_in_at >= ?2) as v_month, '
    '(select count(*) from stores where owner_rep_id = ?1 and deleted_at is null and created_at >= ?3) as s_week, '
    '(select count(*) from visits where rep_id = ?1 and deleted_at is null and check_in_at >= ?3) as v_week, '
    '(select count(*) from stores where owner_rep_id = ?1 and deleted_at is null and created_at >= ?4) as s_day, '
    '(select count(*) from visits where rep_id = ?1 and deleted_at is null and check_in_at >= ?4) as v_day',
    variables: [
      Variable.withString(rep),
      Variable.withDateTime(DateTime(today.year, today.month)),
      // Weeks start on Saturday, as on the server (targets/progress.ts) and the admin dashboard.
      Variable.withDateTime(_startOfDay(today).subtract(Duration(days: (today.weekday + 1) % 7))),
      Variable.withDateTime(_startOfDay(today)),
    ],
    readsFrom: {db.stores, db.visits},
  ).watchSingle();
  return _combine(targets, activity, (ts, a) {
    int pick(String metric, String period) {
      final p = switch (period) { 'daily' => 'day', 'weekly' => 'week', _ => 'month' };
      return a.read<int>('${metric == 'visits' ? 'v' : 's'}_$p');
    }

    return [for (final t in ts) TargetProgress(t, pick(t.metric, t.period))];
  });
});

Stream<R> _combine<A, B, R>(Stream<A> a, Stream<B> b, R Function(A, B) f) {
  late StreamController<R> c;
  A? va;
  B? vb;
  var hasA = false, hasB = false;
  StreamSubscription<A>? sa;
  StreamSubscription<B>? sb;
  void emit() {
    if (hasA && hasB) c.add(f(va as A, vb as B));
  }

  c = StreamController<R>(
    onListen: () {
      sa = a.listen((v) {
        va = v;
        hasA = true;
        emit();
      }, onError: c.addError);
      sb = b.listen((v) {
        vb = v;
        hasB = true;
        emit();
      }, onError: c.addError);
    },
    onCancel: () async {
      await sa?.cancel();
      await sb?.cancel();
    },
  );
  return c.stream;
}

// ------------------------------------------------------------------ sync

class SyncCounts {
  const SyncCounts({this.stores = 0, this.visits = 0, this.photos = 0, this.other = 0, this.failed = const []});
  final int stores;
  final int visits;
  final int photos;
  final int other;
  final List<OutboxOp> failed;
  int get total => stores + visits + photos + other;
}

/// Pending work by type. Photos count both metadata ops and binaries not yet uploaded.
final syncCountsProvider = StreamProvider<SyncCounts>((ref) {
  final db = ref.watch(localDbProvider);
  final ops = db.select(db.outbox).watch();
  final files = (db.select(db.photos)..where((p) => p.uploaded.equals(false) & p.localPath.isNotNull())).watch();
  return _combine(ops, files, (List<OutboxOp> o, List<LocalPhoto> f) {
    final pending = o.where((x) => x.error == null);
    final photoRows = {...pending.where((x) => x.entity == 'photos').map((x) => x.rowId), ...f.map((p) => p.id)};
    return SyncCounts(
      stores: pending.where((x) => x.entity == 'stores').map((x) => x.rowId).toSet().length,
      visits: pending.where((x) => x.entity == 'visits').map((x) => x.rowId).toSet().length,
      photos: photoRows.length,
      other: pending.where((x) => !const {'stores', 'visits', 'photos'}.contains(x.entity)).length,
      failed: o.where((x) => x.error != null).toList(),
    );
  });
});

final lastSyncProvider = StreamProvider<DateTime?>((ref) {
  final db = ref.watch(localDbProvider);
  return (db.select(db.kv)..where((k) => k.key.equals(SyncEngine.kLastSync)))
      .watchSingleOrNull()
      .map((e) => e == null ? null : DateTime.tryParse(e.value)?.toLocal());
});

class SyncState {
  const SyncState({this.running = false, this.last});
  final bool running;
  final SyncReport? last;
}

/// Runs sync on start, when connectivity returns, 5 s after local writes, every 2 minutes,
/// and on demand (plan section 8, "Triggers").
class SyncController extends Notifier<SyncState> {
  Timer? _periodic;
  Timer? _debounce;
  StreamSubscription<List<ConnectivityResult>>? _conn;

  @override
  SyncState build() {
    // Signing out rebuilds this idle, which disposes the signed-in build and its timers. They
    // used to outlive the rep shell and throw every two minutes reading the missing rep.
    if (!ref.watch(sessionProvider.select((s) => s.value != null))) return const SyncState();
    _periodic = Timer.periodic(const Duration(minutes: 2), (_) => unawaited(run()));
    _conn = Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) unawaited(run());
    });
    ref.onDispose(() {
      _periodic?.cancel();
      _debounce?.cancel();
      unawaited(_conn?.cancel());
    });
    Future.microtask(run);
    return const SyncState();
  }

  void afterLocalWrite() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 5), () => unawaited(run()));
  }

  Future<SyncReport> run() async {
    state = SyncState(running: true, last: state.last);
    var report = state.last;
    try {
      final repo = ref.read(repRepositoryProvider);
      final rep = ref.read(repUserProvider).id;
      await repo.claimFor(rep);
      final t = await readThresholds(ref.read(localDbProvider));
      await repo.autoCloseStale(rep, t.visitAutoCloseHours);
      final tracking = TrackingStore(ref.read(localDbProvider));
      await tracking.autoEndStale();
      await tracking.prune(t.trackingKeepDays.round());
      return report = await ref.read(syncEngineProvider).run();
    } finally {
      if (ref.mounted) state = SyncState(last: report); // signed out mid-sync: nothing to update
    }
  }

  Future<void> retryFailed() async {
    await ref.read(syncEngineProvider).retryRejected();
    await run();
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
