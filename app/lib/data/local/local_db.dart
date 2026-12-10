import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_db.g.dart';

/// On-device mirror of the synced tables (plan section 8). The rep UI reads only from here.
/// Column names follow the server's snake_case so sync rows map one to one.

@DataClassName('LocalStore')
class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get territoryId => text().named('territory_id')();
  TextColumn get address => text().nullable()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get gpsAccuracyM => real().named('gps_accuracy_m').nullable()();
  BoolColumn get locationAdjustedManually => boolean().named('location_adjusted_manually').withDefault(const Constant(false))();
  TextColumn get sizeCode => text().named('size_code')();
  TextColumn get categoryCode => text().named('category_code')();
  BoolColumn get hasWarehouse => boolean().named('has_warehouse').withDefault(const Constant(false))();
  BoolColumn get isBenchmark => boolean().named('is_benchmark').withDefault(const Constant(false))();
  IntColumn get businessRating => integer().named('business_rating').nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  /// Why the store was rejected, written by the reviewer (server stores.review_note).
  TextColumn get reviewNote => text().named('review_note').nullable()();
  TextColumn get ownerRepId => text().named('owner_rep_id').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalContact')
class StoreContacts extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().named('store_id')();
  TextColumn get fullName => text().named('full_name')();
  TextColumn get phone => text()();
  TextColumn get roleCode => text().named('role_code')();
  BoolColumn get isPrimary => boolean().named('is_primary').withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalVisit')
class Visits extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().named('store_id')();
  TextColumn get repId => text().named('rep_id')();
  TextColumn get repName => text().named('rep_name').nullable()();
  DateTimeColumn get checkInAt => dateTime().named('check_in_at')();
  RealColumn get checkInLat => real().named('check_in_lat')();
  RealColumn get checkInLng => real().named('check_in_lng')();
  RealColumn get checkInAccuracyM => real().named('check_in_accuracy_m').nullable()();
  RealColumn get checkInDistanceM => real().named('check_in_distance_m').nullable()();
  DateTimeColumn get checkOutAt => dateTime().named('check_out_at').nullable()();
  RealColumn get checkOutLat => real().named('check_out_lat').nullable()();
  RealColumn get checkOutLng => real().named('check_out_lng').nullable()();
  IntColumn get cooperationLevel => integer().named('cooperation_level').nullable()();
  TextColumn get summary => text().nullable()();
  BoolColumn get autoClosed => boolean().named('auto_closed').withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalPhoto')
class Photos extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().named('store_id')();
  TextColumn get visitId => text().named('visit_id').nullable()();
  TextColumn get kind => text()();
  DateTimeColumn get takenAt => dateTime().named('taken_at')();
  RealColumn get takenLat => real().named('taken_lat').nullable()();
  RealColumn get takenLng => real().named('taken_lng').nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  IntColumn get bytes => integer().nullable()();

  /// File on this device; null for photos that came from the server.
  TextColumn get localPath => text().named('local_path').nullable()();

  /// True once the binary is on the server (always true for pulled photos).
  BoolColumn get uploaded => boolean().withDefault(const Constant(false))();
  TextColumn get uploadError => text().named('upload_error').nullable()();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalTask')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get storeId => text().named('store_id').nullable()();
  TextColumn get territoryId => text().named('territory_id').nullable()();
  TextColumn get priority => text().withDefault(const Constant('normal'))();
  TextColumn get dueDate => text().named('due_date').nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get completedAt => dateTime().named('completed_at').nullable()();
  TextColumn get completedVisitId => text().named('completed_visit_id').nullable()();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalTarget')
class Targets extends Table {
  TextColumn get id => text()();
  TextColumn get metric => text()();
  TextColumn get period => text()();
  IntColumn get targetValue => integer().named('target_value')();
  TextColumn get startsOn => text().named('starts_on')();
  TextColumn get endsOn => text().named('ends_on').nullable()();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalLookup')
class LookupOptions extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get code => text()();
  TextColumn get labelAr => text().named('label_ar')();
  TextColumn get labelEn => text().named('label_en')();
  IntColumn get sortOrder => integer().named('sort_order').withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().named('is_active').withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalTerritory')
class Territories extends Table {
  TextColumn get id => text()();
  TextColumn get nameAr => text().named('name_ar')();
  TextColumn get nameEn => text().named('name_en').nullable()();
  TextColumn get governorate => text()();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Server thresholds (metres, hours) delivered through sync.
@DataClassName('LocalSetting')
class Settings extends Table {
  TextColumn get key => text()();
  RealColumn get value => real()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Pending writes, sent to /sync/push in [seq] order (plan section 8).
@DataClassName('OutboxOp')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get opId => text().named('op_id').unique()();
  TextColumn get entity => text().named('table_name')();
  TextColumn get rowId => text().named('row_id')();
  TextColumn get action => text()();
  TextColumn get fieldsJson => text().named('fields_json')();
  DateTimeColumn get clientUpdatedAt => dateTime().named('client_updated_at')();

  /// Set when the server rejected the op; rejected ops are shown on the sync screen and never block others.
  TextColumn get error => text().nullable()();
}

/// Small key/value state: sync cursor, last sync time, the store-form draft.
@DataClassName('KvEntry')
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The rep's shifts (plan section 9). Not part of pull sync: uploaded to /shifts/start and /shifts/:id/end.
@DataClassName('LocalShift')
class Shifts extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime().named('started_at')();
  DateTimeColumn get endedAt => dateTime().named('ended_at').nullable()();
  BoolColumn get startSent => boolean().named('start_sent').withDefault(const Constant(false))();
  BoolColumn get endSent => boolean().named('end_sent').withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tracking points waiting for upload; deleted once the server confirms (plan section 9).
@DataClassName('LocalPoint')
class LocationPoints extends Table {
  TextColumn get id => text()();
  TextColumn get shiftId => text().named('shift_id').nullable()();
  DateTimeColumn get recordedAt => dateTime().named('recorded_at')();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get accuracyM => real().named('accuracy_m').nullable()();
  RealColumn get speedMps => real().named('speed_mps').nullable()();
  IntColumn get batteryPct => integer().named('battery_pct').nullable()();
  BoolColumn get isMocked => boolean().named('is_mocked').withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Location services off, permission downgraded, mocked location; uploaded to /tracking-events.
@DataClassName('LocalTrackingEvent')
class TrackingEvents extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  DateTimeColumn get occurredAt => dateTime().named('occurred_at')();
  TextColumn get detailJson => text().named('detail_json').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Stores, StoreContacts, Visits, Photos, Tasks, Targets, LookupOptions, Territories, Settings, Outbox, Kv,
  Shifts, LocationPoints, TrackingEvents,
])
class LocalDb extends _$LocalDb {
  LocalDb([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'mrj'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(shifts);
            await m.createTable(locationPoints);
            await m.createTable(trackingEvents);
          }
          if (from < 3) await m.addColumn(stores, stores.reviewNote);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // A rep holds thousands of stores, visits and photos; without these every store list,
          // search and detail query scans whole tables (seconds on a phone). Idempotent.
          for (final t in ['store_contacts', 'visits', 'photos', 'tasks']) {
            await customStatement('CREATE INDEX IF NOT EXISTS ${t}_store_id ON $t (store_id)');
          }
        },
      );
}
