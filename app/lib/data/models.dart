// Typed views over API JSON. Parsing is tolerant: missing optional fields become null.

typedef Json = Map<String, dynamic>;

DateTime? _dt(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
double? _d(Object? v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
int _i(Object? v) => v == null ? 0 : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
int? _in(Object? v) => v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
String? _s(Object? v) => v?.toString();
List<Json> _list(Object? v) => v is List ? v.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList() : const [];

class Page<T> {
  const Page(this.items, this.nextCursor);
  final List<T> items;
  final String? nextCursor;

  static Page<T> parse<T>(Json j, T Function(Json) f) => Page(_list(j['items']).map(f).toList(), _s(j['next_cursor']));
}

enum Role { rep, supervisor, admin }

Role roleOf(String s) => Role.values.firstWhere((r) => r.name == s, orElse: () => Role.rep);

class AppUser {
  AppUser.fromJson(Json j)
      : id = '${j['id']}',
        username = '${j['username'] ?? ''}',
        fullName = '${j['full_name'] ?? ''}',
        phone = _s(j['phone']),
        role = roleOf('${j['role']}'),
        supervisorId = _s(j['supervisor_id']),
        isActive = j['is_active'] != false,
        boundDeviceId = _s(j['bound_device_id']),
        territoryIds = (j['territory_ids'] as List?)?.map((e) => '$e').toList() ?? const [],
        lastSeenAt = _dt(j['last_seen_at']),
        storesToday = _i(j['stores_today']),
        visitsToday = _i(j['visits_today']),
        onShift = j['on_shift'] == true;

  final String id;
  final String username;
  final String fullName;
  final String? phone;
  final Role role;
  final String? supervisorId;
  final bool isActive;
  final String? boundDeviceId;
  final List<String> territoryIds;
  final DateTime? lastSeenAt;
  final int storesToday;
  final int visitsToday;
  final bool onShift;
}

class Territory {
  Territory.fromJson(Json j)
      : id = '${j['id']}',
        nameAr = '${j['name_ar'] ?? ''}',
        nameEn = _s(j['name_en']),
        governorate = '${j['governorate'] ?? ''}',
        storeCount = _i(j['store_count']),
        repCount = _i(j['rep_count']);

  final String id;
  final String nameAr;
  final String? nameEn;
  final String governorate;
  final int storeCount;
  final int repCount;

  String name(bool ar) => ar ? nameAr : (nameEn?.isNotEmpty == true ? nameEn! : nameAr);
}

class LookupOption {
  LookupOption.fromJson(Json j)
      : id = '${j['id']}',
        kind = '${j['kind']}',
        code = '${j['code']}',
        labelAr = '${j['label_ar']}',
        labelEn = '${j['label_en']}',
        hintAr = _s(j['hint_ar']),
        hintEn = _s(j['hint_en']),
        sortOrder = _i(j['sort_order']),
        isActive = j['is_active'] != false;

  final String id;
  final String kind;
  final String code;
  final String labelAr;
  final String labelEn;
  final String? hintAr;
  final String? hintEn;
  final int sortOrder;
  final bool isActive;

  String label(bool ar) => ar ? labelAr : labelEn;
}

class StoreRow {
  StoreRow.fromJson(Json j)
      : id = '${j['id']}',
        name = '${j['name']}',
        status = '${j['status']}',
        sizeCode = '${j['size_code']}',
        categoryCode = '${j['category_code']}',
        isBenchmark = j['is_benchmark'] == true,
        hasWarehouse = j['has_warehouse'] == true,
        rating = _in(j['business_rating']),
        address = _s(j['address']),
        createdAt = _dt(j['created_at']),
        territoryId = '${j['territory_id']}',
        territoryNameAr = '${j['territory_name_ar'] ?? ''}',
        territoryNameEn = _s(j['territory_name_en']),
        repId = '${j['owner_rep_id']}',
        repName = '${j['rep_name'] ?? ''}',
        lat = _d(j['lat']) ?? 0,
        lng = _d(j['lng']) ?? 0,
        lastVisitAt = _dt(j['last_visit_at']),
        phone = _s(j['phone']);

  final String id;
  final String name;
  final String status;
  final String sizeCode;
  final String categoryCode;
  final bool isBenchmark;
  final bool hasWarehouse;
  final int? rating;
  final String? address;
  final DateTime? createdAt;
  final String territoryId;
  final String territoryNameAr;
  final String? territoryNameEn;
  final String repId;
  final String repName;
  final double lat;
  final double lng;
  final DateTime? lastVisitAt;
  final String? phone;

  String territory(bool ar) => ar ? territoryNameAr : (territoryNameEn ?? territoryNameAr);
}

class Contact {
  Contact.fromJson(Json j)
      : id = '${j['id']}',
        fullName = '${j['full_name']}',
        phone = '${j['phone']}',
        roleCode = '${j['role_code']}',
        isPrimary = j['is_primary'] == true;
  final String id;
  final String fullName;
  final String phone;
  final String roleCode;
  final bool isPrimary;
}

class PhotoRef {
  PhotoRef.fromJson(Json j)
      : id = '${j['id']}',
        kind = '${j['kind']}',
        uploaded = j['uploaded'] == true,
        takenAt = _dt(j['taken_at']);
  final String id;
  final String kind;
  final bool uploaded;
  final DateTime? takenAt;
}

class VisitRow {
  VisitRow.fromJson(Json j)
      : id = '${j['id']}',
        storeId = _s(j['store_id']),
        storeName = _s(j['store_name']),
        territoryName = _s(j['territory_name']),
        repName = _s(j['rep_name']),
        checkInAt = _dt(j['check_in_at']),
        checkOutAt = _dt(j['check_out_at']),
        cooperation = _in(j['cooperation_level']),
        summary = _s(j['summary']),
        autoClosed = j['auto_closed'] == true,
        distanceM = _d(j['check_in_distance_m']),
        lat = _d(j['lat']),
        lng = _d(j['lng']);
  final String id;
  final String? storeId;
  final String? storeName;
  final String? territoryName;
  final String? repName;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final int? cooperation;
  final String? summary;
  final bool autoClosed;
  final double? distanceM;
  final double? lat;
  final double? lng;

  Duration? get duration => checkInAt != null && checkOutAt != null ? checkOutAt!.difference(checkInAt!) : null;
}

class AuditEntry {
  AuditEntry.fromJson(Json j)
      : action = '${j['action']}',
        at = _dt(j['at']),
        actorName = _s(j['actor_name']),
        changed = j['changed'] is Map ? Map<String, dynamic>.from(j['changed'] as Map) : const {};
  final String action;
  final DateTime? at;
  final String? actorName;
  final Map<String, dynamic> changed;
}

class StoreDetail {
  StoreDetail.fromJson(Json j)
      : row = StoreRow.fromJson({...j, 'phone': null, 'last_visit_at': null}),
        notes = _s(j['notes']),
        reviewNote = _s(j['review_note']),
        reviewedByName = _s(j['reviewed_by_name']),
        reviewedAt = _dt(j['reviewed_at']),
        gpsAccuracy = _d(j['gps_accuracy_m']),
        adjusted = j['location_adjusted_manually'] == true,
        contacts = _list(j['contacts']).map(Contact.fromJson).toList(),
        photos = _list(j['photos']).map(PhotoRef.fromJson).toList(),
        visits = _list(j['visits']).map(VisitRow.fromJson).toList(),
        audit = _list(j['audit']).map(AuditEntry.fromJson).toList();

  final StoreRow row;
  final String? notes;
  final String? reviewNote;
  final String? reviewedByName;
  final DateTime? reviewedAt;
  final double? gpsAccuracy;
  final bool adjusted;
  final List<Contact> contacts;
  final List<PhotoRef> photos;
  final List<VisitRow> visits;
  final List<AuditEntry> audit;
}

class DuplicatePair {
  DuplicatePair.fromJson(Json j)
      : aId = '${j['a_id']}',
        bId = '${j['b_id']}',
        reason = '${j['reason']}',
        aName = '${j['a_name'] ?? ''}',
        bName = '${j['b_name'] ?? ''}',
        distanceM = _d(j['distance_m']) ?? 0,
        similarity = _d(j['similarity']) ?? 0;
  final String aId;
  final String bId;
  final String reason;
  final String aName;
  final String bName;
  final double distanceM;
  final double similarity;
}

class MapPoint {
  MapPoint.fromJson(Json j)
      : kind = '${j['kind']}',
        id = _s(j['id']),
        lat = _d(j['lat']) ?? 0,
        lng = _d(j['lng']) ?? 0,
        count = _i(j['count']),
        sizeCode = _s(j['size_code']),
        isBenchmark = j['is_benchmark'] == true,
        status = _s(j['status']),
        name = _s(j['name']);
  final String kind;
  final String? id;
  final double lat;
  final double lng;
  final int count;
  final String? sizeCode;
  final bool isBenchmark;
  final String? status;
  final String? name;

  bool get isCluster => kind == 'cluster';
}

class LiveRep {
  LiveRep.fromJson(Json j)
      : repId = '${j['rep_id']}',
        fullName = '${j['full_name']}',
        lat = _d(j['lat']),
        lng = _d(j['lng']),
        recordedAt = _dt(j['recorded_at']),
        battery = _in(j['battery_pct']),
        onShift = j['shift_id'] != null,
        shiftStartedAt = _dt(j['shift_started_at']),
        signalLost = j['signal_lost'] == true,
        visitsToday = _i(j['visits_today']),
        storesToday = _i(j['stores_today']),
        territoryName = _s(j['territory_name']);
  final String repId;
  final String fullName;
  final double? lat;
  final double? lng;
  final DateTime? recordedAt;
  final int? battery;
  final bool onShift;
  final DateTime? shiftStartedAt;
  final bool signalLost;
  final int visitsToday;
  final int storesToday;
  final String? territoryName;
}

class TrackPoint {
  TrackPoint.fromJson(Json j)
      : lat = _d(j['lat']) ?? 0,
        lng = _d(j['lng']) ?? 0,
        at = _dt(j['recorded_at']),
        mocked = j['is_mocked'] == true;
  final double lat;
  final double lng;
  final DateTime? at;
  final bool mocked;
}

class Track {
  Track.fromJson(Json j)
      : points = _list(j['points']).map(TrackPoint.fromJson).toList(),
        visits = _list(j['visits']).map(VisitRow.fromJson).toList(),
        distanceM = _d(j['distance_m']) ?? 0,
        events = _list(j['events']).map((e) => (kind: '${e['kind']}', at: _dt(e['occurred_at']))).toList(),
        shifts = _list(j['shifts']).map((e) => (start: _dt(e['started_at']), end: _dt(e['ended_at']))).toList();
  final List<TrackPoint> points;
  final List<VisitRow> visits;
  final double distanceM;
  final List<({String kind, DateTime? at})> events;
  final List<({DateTime? start, DateTime? end})> shifts;
}

class TaskItem {
  TaskItem.fromJson(Json j)
      : id = '${j['id']}',
        type = '${j['type']}',
        title = '${j['title']}',
        description = _s(j['description']),
        assignedTo = '${j['assigned_to'] ?? ''}',
        assigneeName = '${j['assignee_name'] ?? ''}',
        storeId = _s(j['store_id']),
        storeName = _s(j['store_name']),
        territoryId = _s(j['territory_id']),
        territoryName = _s(j['territory_name']),
        priority = '${j['priority']}',
        dueDate = _s(j['due_date']) == null ? null : DateTime.tryParse('${j['due_date']}'),
        status = '${j['status']}',
        completedAt = _dt(j['completed_at']),
        overdue = j['overdue'] == true;
  final String id;
  final String type;
  final String title;
  final String? description;
  final String assignedTo;
  final String assigneeName;
  final String? storeId;
  final String? storeName;
  final String? territoryId;
  final String? territoryName;
  final String priority;
  final DateTime? dueDate;
  final String status;
  final DateTime? completedAt;
  final bool overdue;
}

class TargetProgress {
  TargetProgress.fromJson(Json j)
      : id = '${j['id']}',
        userId = '${j['user_id']}',
        userName = '${j['user_name']}',
        metric = '${j['metric']}',
        period = '${j['period']}',
        targetValue = _i(j['target_value']),
        achieved = _i(j['achieved']),
        pct = _d(j['pct']) ?? 0,
        startsOn = _s(j['starts_on']),
        endsOn = _s(j['ends_on']),
        periodStart = _dt(j['period_start']),
        periodEnd = _dt(j['period_end']);
  final String id;
  final String userId;
  final String userName;
  final String metric;
  final String period;
  final int targetValue;
  final int achieved;
  final double pct;
  final String? startsOn;
  final String? endsOn;
  final DateTime? periodStart;
  final DateTime? periodEnd;
}

class AppVersionInfo {
  AppVersionInfo.fromJson(Json j)
      : platform = '${j['platform']}',
        latest = '${j['latest']}',
        minSupported = '${j['min_supported']}',
        downloadUrl = _s(j['download_url']),
        notes = _s(j['notes']);
  final String platform;
  final String latest;
  final String minSupported;
  final String? downloadUrl;
  final String? notes;
}

/// Generic numeric accessors for report rows.
extension JsonNum on Json {
  int i(String k) => _i(this[k]);
  double? d(String k) => _d(this[k]);
  String s(String k) => '${this[k] ?? ''}';
  DateTime? dt(String k) => _dt(this[k]);
}

List<Json> jsonList(Object? v) => _list(v);
