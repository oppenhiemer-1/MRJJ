import 'dart:typed_data';

import 'api_client.dart';
import 'models.dart';

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Filters shared by the stores grid, the map and the export (server: StoreFilters).
class StoreFilter {
  const StoreFilter({
    this.q = '',
    this.status,
    this.sizeCode,
    this.categoryCode,
    this.territoryId,
    this.repId,
    this.benchmark,
    this.staleDays,
  });

  final String q;
  final String? status;
  final String? sizeCode;
  final String? categoryCode;
  final String? territoryId;
  final String? repId;
  final bool? benchmark;
  final int? staleDays;

  bool get isEmpty =>
      q.isEmpty && status == null && sizeCode == null && categoryCode == null && territoryId == null && repId == null && benchmark == null && staleDays == null;

  StoreFilter copyWith({
    String? q,
    String? Function()? status,
    String? Function()? sizeCode,
    String? Function()? categoryCode,
    String? Function()? territoryId,
    String? Function()? repId,
    bool? Function()? benchmark,
    int? Function()? staleDays,
  }) =>
      StoreFilter(
        q: q ?? this.q,
        status: status != null ? status() : this.status,
        sizeCode: sizeCode != null ? sizeCode() : this.sizeCode,
        categoryCode: categoryCode != null ? categoryCode() : this.categoryCode,
        territoryId: territoryId != null ? territoryId() : this.territoryId,
        repId: repId != null ? repId() : this.repId,
        benchmark: benchmark != null ? benchmark() : this.benchmark,
        staleDays: staleDays != null ? staleDays() : this.staleDays,
      );

  Map<String, Object?> toQuery() => {
        'q': q,
        'status': status,
        'size_code': sizeCode,
        'category_code': categoryCode,
        'territory_id': territoryId,
        'owner_rep_id': repId,
        'is_benchmark': benchmark,
        'stale_days': staleDays,
      };

  @override
  bool operator ==(Object other) =>
      other is StoreFilter &&
      other.q == q &&
      other.status == status &&
      other.sizeCode == sizeCode &&
      other.categoryCode == categoryCode &&
      other.territoryId == territoryId &&
      other.repId == repId &&
      other.benchmark == benchmark &&
      other.staleDays == staleDays;

  @override
  int get hashCode => Object.hash(q, status, sizeCode, categoryCode, territoryId, repId, benchmark, staleDays);
}

class AdminApi {
  AdminApi(this.c);
  final ApiClient c;

  // --- auth / meta
  Future<Json> login(String username, String password, String deviceId) =>
      c.post('/auth/login', {'username': username, 'password': password, 'device_id': deviceId}, true);
  Future<void> logout(String refreshToken) => c.post('/auth/logout', {'refresh_token': refreshToken}, true);
  Future<AppUser> me() async => AppUser.fromJson(await meJson());
  Future<Json> meJson() => c.get('/auth/me');
  Future<AppVersionInfo> appVersion(String platform) async =>
      AppVersionInfo.fromJson(await c.get('/app/version', query: {'platform': platform}, noAuth: true));
  Future<AppVersionInfo> setAppVersion(String platform, Json body) async =>
      AppVersionInfo.fromJson(await c.put('/app/version/$platform', body));
  Future<Map<String, num>> settings() async => (await c.get('/settings')).map((k, v) => MapEntry(k, v as num));
  Future<Map<String, num>> setSetting(String key, num value) async =>
      (await c.put('/settings/$key', {'value': value})).map((k, v) => MapEntry(k, v as num));

  // --- lookups / territories / users
  Future<List<LookupOption>> lookups() async => Page.parse(await c.get('/lookups'), LookupOption.fromJson).items;
  Future<void> createLookup(Json body) => c.post('/lookups', body);
  Future<void> updateLookup(String id, Json body) => c.patch('/lookups/$id', body);

  Future<Page<Territory>> territories({String? cursor, String q = '', int limit = 200}) async =>
      Page.parse(await c.get('/territories', query: {'cursor': cursor, 'q': q, 'limit': limit}), Territory.fromJson);
  Future<void> createTerritory(Json body) => c.post('/territories', body);
  Future<void> updateTerritory(String id, Json body) => c.patch('/territories/$id', body);
  Future<void> deleteTerritory(String id) => c.delete('/territories/$id');

  Future<Page<AppUser>> users({String? cursor, String? role, String q = '', bool? active, int limit = 100}) async => Page.parse(
      await c.get('/users', query: {'cursor': cursor, 'role': role, 'q': q, 'active': active, 'limit': limit}), AppUser.fromJson);
  Future<AppUser> user(String id) async => AppUser.fromJson(await c.get('/users/$id'));
  Future<AppUser> createUser(Json body) async => AppUser.fromJson(await c.post('/users', body));
  Future<AppUser> updateUser(String id, Json body) async => AppUser.fromJson(await c.patch('/users/$id', body));
  Future<void> unbindDevice(String id) => c.post('/users/$id/unbind-device');
  Future<void> deactivate(String id) => c.post('/users/$id/deactivate');
  Future<void> activate(String id) => c.post('/users/$id/activate');

  /// Walks keyset pages to collect every row of a bounded set (reps, territories).
  Future<List<T>> all<T>(Future<Page<T>> Function(String? cursor) fetch) async {
    final out = <T>[];
    String? cursor;
    do {
      final p = await fetch(cursor);
      out.addAll(p.items);
      cursor = p.nextCursor;
    } while (cursor != null);
    return out;
  }

  // --- stores
  Future<Page<StoreRow>> stores(StoreFilter f, {String sort = 'created_at', bool asc = false, String? cursor, int limit = 100}) async =>
      Page.parse(
          await c.get('/stores', query: {...f.toQuery(), 'sort': sort, 'dir': asc ? 'asc' : 'desc', 'cursor': cursor, 'limit': limit}),
          StoreRow.fromJson);
  Future<({int total, int pending})> storeCount(StoreFilter f) async {
    final j = await c.get('/stores/count', query: f.toQuery());
    return (total: j.i('total'), pending: j.i('pending'));
  }

  Future<StoreDetail> store(String id) async => StoreDetail.fromJson(await c.get('/stores/$id'));
  Future<void> updateStore(String id, Json body) => c.patch('/stores/$id', body);
  Future<void> approve(String id) => c.post('/stores/$id/approve');
  Future<void> reject(String id, String note) => c.post('/stores/$id/reject', {'note': note});
  Future<void> bulkApprove(List<String> ids) => c.post('/stores/bulk-approve', {'ids': ids});
  Future<void> merge(String sourceId, String intoId, Json fields) => c.post('/stores/$sourceId/merge', {'into': intoId, 'fields': fields});
  Future<Page<DuplicatePair>> duplicates({String? cursor, int limit = 50}) async =>
      Page.parse(await c.get('/stores/duplicates', query: {'cursor': cursor, 'limit': limit}), DuplicatePair.fromJson);
  Future<Uint8List> exportStores(StoreFilter f, String lang) => c.bytes('/stores/export.xlsx', query: {...f.toQuery(), 'lang': lang});
  Future<List<MapPoint>> mapPoints(StoreFilter f, List<double> bbox, int zoom) async =>
      jsonList((await c.get('/stores/map', query: {...f.toQuery(), 'bbox': bbox.map((e) => e.toStringAsFixed(6)).join(','), 'zoom': zoom}))['items'])
          .map(MapPoint.fromJson)
          .toList();
  /// [thumb] asks for the server's small copy (400 px long edge) for tiles.
  Future<Uint8List> photo(String id, {bool thumb = false}) => c.bytes('/photos/$id', query: thumb ? {'size': 'thumb'} : null);

  // --- reps / tracking
  Future<({List<LiveRep> reps, int lostMinutes})> liveReps() async {
    final j = await c.get('/reps/live');
    return (reps: jsonList(j['items']).map(LiveRep.fromJson).toList(), lostMinutes: j.i('signal_lost_minutes'));
  }

  Future<Track> track(String repId, DateTime day) async => Track.fromJson(await c.get('/reps/$repId/track', query: {'date': ymd(day)}));
  Future<Json> repSummary(String repId) => c.get('/reps/$repId/summary');

  // --- tasks / targets
  Future<Page<TaskItem>> tasks({String? cursor, String? assignedTo, String? status, String? priority, String? territoryId, bool overdue = false, String q = '', DateTime? dueFrom, DateTime? dueTo, int limit = 100}) async =>
      Page.parse(
          await c.get('/tasks', query: {
            'cursor': cursor, 'assigned_to': assignedTo, 'status': status, 'priority': priority,
            'territory_id': territoryId, 'overdue': overdue ? 'true' : null, 'q': q, 'limit': limit,
            'due_from': dueFrom == null ? null : ymd(dueFrom), 'due_to': dueTo == null ? null : ymd(dueTo),
          }),
          TaskItem.fromJson);
  Future<Json> tasksSummary() => c.get('/tasks/summary');
  Future<void> createTasks(Json body) => c.post('/tasks', body);
  Future<void> updateTask(String id, Json body) => c.patch('/tasks/$id', body);
  Future<void> deleteTask(String id) => c.delete('/tasks/$id');

  Future<List<TargetProgress>> targets({String? userId}) async =>
      Page.parse(await c.get('/targets', query: {'user_id': userId}), TargetProgress.fromJson).items;
  Future<void> createTargets(Json body) => c.post('/targets', body);
  Future<void> updateTarget(String id, Json body) => c.patch('/targets/$id', body);
  Future<void> deleteTarget(String id) => c.delete('/targets/$id');

  // --- reports
  Future<Json> dashboard(DateTime from, DateTime to) => c.get('/reports/dashboard', query: {'from': ymd(from), 'to': ymd(to)});
  Future<Json> report(String name, Map<String, Object?> query) => c.get('/reports/$name', query: query);
  Future<Uint8List> reportXlsx(String name, Map<String, Object?> query) => c.bytes('/reports/$name', query: {...query, 'format': 'xlsx'});
}
