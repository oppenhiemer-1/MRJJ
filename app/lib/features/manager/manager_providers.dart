import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/admin_api.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../admin/dashboard/dashboard_screen.dart' show DashPeriod, periodRange;

export '../admin/dashboard/dashboard_screen.dart' show DashPeriod;

// The manager view is online-only (plan 11): everything here reads the same server endpoints as
// the Windows admin app, which scope supervisors to their own team and territories.

/// How often the Map and Reps tabs refresh live rep positions.
const livePoll = Duration(seconds: 30);

/// Keeps a provider's last value for [d] after its last listener leaves, so switching tabs
/// shows the previous data at once instead of a spinner.
void cacheFor(Ref ref, Duration d) {
  final link = ref.keepAlive();
  Timer? t;
  ref.onCancel(() => t = Timer(d, link.close));
  ref.onResume(() => t?.cancel());
  ref.onDispose(() => t?.cancel());
}

/// Cached data belongs to the signed-in user; a new sign-in starts from scratch.
String? _userId(Ref ref) => ref.watch(sessionProvider.select((s) => s.value?.id));

// ------------------------------------------------------------------ stores

class ManagerStoreFilter extends Notifier<StoreFilter> {
  @override
  StoreFilter build() {
    _userId(ref);
    return const StoreFilter();
  }

  void setText(String q) => state = state.copyWith(q: q);
  void toggleStatus(String s) => state = state.copyWith(status: () => state.status == s ? null : s);
  void toggleBenchmark() => state = state.copyWith(benchmark: () => state.benchmark == true ? null : true);
  void setSize(String? v) => state = state.copyWith(sizeCode: () => v);
  void setCategory(String? v) => state = state.copyWith(categoryCode: () => v);
  void setStaleDays(int? d) => state = state.copyWith(staleDays: () => d);

  /// "All": drops every chip but keeps the search text.
  void clearChips() => state = StoreFilter(q: state.q);
}

final managerStoreFilterProvider = NotifierProvider<ManagerStoreFilter, StoreFilter>(ManagerStoreFilter.new);

/// Store rows loaded so far for the current filter (server keyset pages).
class StorePages {
  const StorePages(this.items, this.nextCursor, {this.loadingMore = false, this.moreError});

  final List<StoreRow> items;
  final String? nextCursor;
  final bool loadingMore;
  final Object? moreError;

  bool get hasMore => nextCursor != null;
}

class ManagerStores extends AsyncNotifier<StorePages> {
  static const pageSize = 50;

  @override
  Future<StorePages> build() async {
    _userId(ref);
    final p = await ref.watch(adminApiProvider).stores(ref.watch(managerStoreFilterProvider), limit: pageSize);
    return StorePages(p.items, p.nextCursor);
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingMore || state.isLoading) return;
    final filter = ref.read(managerStoreFilterProvider);
    state = AsyncData(StorePages(cur.items, cur.nextCursor, loadingMore: true));
    StorePages next;
    try {
      final p = await ref.read(adminApiProvider).stores(filter, cursor: cur.nextCursor, limit: pageSize);
      next = StorePages([...cur.items, ...p.items], p.nextCursor);
    } catch (e) {
      next = StorePages(cur.items, cur.nextCursor, moreError: e);
    }
    // The filter may have changed (and the list reloaded) while this page was on its way.
    if (ref.mounted && ref.read(managerStoreFilterProvider) == filter && !state.isLoading) state = AsyncData(next);
  }
}

final managerStoresProvider = AsyncNotifierProvider<ManagerStores, StorePages>(ManagerStores.new);

/// Number of stores matching the current filter.
final managerStoreCountProvider = FutureProvider.autoDispose<int>((ref) async {
  return (await ref.watch(adminApiProvider).storeCount(ref.watch(managerStoreFilterProvider))).total;
});

final managerStoreProvider = FutureProvider.autoDispose.family<StoreDetail, String>((ref, id) => ref.watch(adminApiProvider).store(id));

final managerPhotoProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, id) {
  cacheFor(ref, const Duration(minutes: 5));
  return ref.watch(adminApiProvider).photo(id);
});

/// "Not visited in N days" uses the server's stale_store_days setting (plan 13).
final staleDaysProvider = Provider.autoDispose<int>((ref) => (ref.watch(settingsProvider).value?['stale_store_days'] ?? 30).round());

// ------------------------------------------------------------------ reps

/// Live rep positions with today's counts; refreshed every [livePoll] while a tab shows them.
final liveRepsProvider = FutureProvider.autoDispose<({List<LiveRep> reps, int lostMinutes})>((ref) {
  _userId(ref);
  cacheFor(ref, const Duration(minutes: 1));
  final t = Timer(livePoll, ref.invalidateSelf);
  ref.onDispose(t.cancel);
  return ref.watch(adminApiProvider).liveReps();
});

/// Signal lost first (needs attention), then on shift, then off shift; by name within each.
List<LiveRep> sortReps(Iterable<LiveRep> reps) => [...reps]
  ..sort((a, b) {
    int rank(LiveRep r) => r.signalLost ? 0 : (r.onShift ? 1 : 2);
    final c = rank(a).compareTo(rank(b));
    return c != 0 ? c : a.fullName.compareTo(b.fullName);
  });

// ------------------------------------------------------------------ summary

class ManagerPeriod extends Notifier<DashPeriod> {
  @override
  DashPeriod build() => DashPeriod.today;
  void set(DashPeriod p) => state = p;
}

final managerPeriodProvider = NotifierProvider<ManagerPeriod, DashPeriod>(ManagerPeriod.new);

/// Headline KPIs for the period (server /reports/dashboard, scoped like the Windows dashboard).
final managerSummaryProvider = FutureProvider.autoDispose<Json>((ref) {
  _userId(ref);
  cacheFor(ref, const Duration(minutes: 2));
  final r = periodRange(ref.watch(managerPeriodProvider));
  return ref.watch(adminApiProvider).dashboard(r.start, r.end);
});
