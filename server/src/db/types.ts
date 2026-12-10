import type { ColumnType, Generated } from 'kysely';

/** PostGIS geography columns are read through ST_X/ST_Y; their raw value is opaque. */
type Geo = ColumnType<string, string, string>;
type Ts = ColumnType<Date, Date | string, Date | string>;
type Json = ColumnType<Record<string, unknown>, string, string>;
type Seq = ColumnType<string, never, never>;

export interface UsersTable {
  id: string;
  username: string;
  password_hash: string;
  full_name: string;
  phone: string | null;
  role: 'rep' | 'supervisor' | 'admin';
  supervisor_id: string | null;
  is_active: boolean;
  bound_device_id: string | null;
  field_ts: Json;
  created_at: Ts;
  updated_at: Ts;
  server_seq: Seq;
}

export interface RefreshTokensTable {
  id: string;
  user_id: string;
  token_hash: string;
  device_id: string;
  expires_at: Ts;
  revoked_at: Ts | null;
}

export interface TerritoriesTable {
  id: string;
  name_ar: string;
  name_en: string | null;
  governorate: string;
  boundary: Geo | null;
  field_ts: Json;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface UserTerritoriesTable {
  user_id: string;
  territory_id: string;
}

export interface LookupOptionsTable {
  id: string;
  kind: 'store_size' | 'store_category' | 'contact_role';
  code: string;
  label_ar: string;
  label_en: string;
  hint_ar: string | null;
  hint_en: string | null;
  sort_order: number;
  is_active: boolean;
  field_ts: Json;
  updated_at: Ts;
  server_seq: Seq;
}

export interface StoresTable {
  id: string;
  name: string;
  territory_id: string;
  address: string | null;
  location: Geo;
  gps_accuracy_m: number | null;
  location_adjusted_manually: boolean;
  size_code: string;
  category_code: string;
  has_warehouse: boolean;
  is_benchmark: boolean;
  business_rating: number | null;
  notes: string | null;
  status: 'pending' | 'approved' | 'rejected';
  reviewed_by: string | null;
  reviewed_at: Ts | null;
  review_note: string | null;
  merged_into: string | null;
  owner_rep_id: string;
  field_ts: Json;
  created_by: string;
  updated_by: string;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface StoreContactsTable {
  id: string;
  store_id: string;
  full_name: string;
  phone: string;
  role_code: string;
  is_primary: boolean;
  field_ts: Json;
  created_by: string;
  updated_by: string;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface VisitsTable {
  id: string;
  store_id: string;
  rep_id: string;
  check_in_at: Ts;
  check_in_location: Geo;
  check_in_accuracy_m: number | null;
  check_in_distance_m: number | null;
  check_out_at: Ts | null;
  check_out_location: Geo | null;
  cooperation_level: number | null;
  summary: string | null;
  auto_closed: boolean;
  field_ts: Json;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface PhotosTable {
  id: string;
  store_id: string;
  visit_id: string | null;
  kind: 'storefront' | 'interior' | 'other';
  storage_key: string | null;
  width: number | null;
  height: number | null;
  bytes: number | null;
  taken_at: Ts;
  taken_location: Geo | null;
  field_ts: Json;
  created_by: string;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface TasksTable {
  id: string;
  type: 'visit_store' | 'cover_territory' | 'update_store';
  title: string;
  description: string | null;
  assigned_to: string;
  assigned_by: string;
  store_id: string | null;
  territory_id: string | null;
  priority: 'low' | 'normal' | 'high';
  due_date: ColumnType<string | null, string | null, string | null>;
  status: 'open' | 'done' | 'cancelled';
  completed_at: Ts | null;
  completed_visit_id: string | null;
  field_ts: Json;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface TargetsTable {
  id: string;
  user_id: string;
  metric: 'new_stores' | 'visits';
  period: 'daily' | 'weekly' | 'monthly';
  target_value: number;
  starts_on: ColumnType<string, string, string>;
  ends_on: ColumnType<string | null, string | null, string | null>;
  field_ts: Json;
  created_by: string;
  created_at: Ts;
  updated_at: Ts;
  deleted_at: Ts | null;
  server_seq: Seq;
}

export interface ShiftsTable {
  id: string;
  rep_id: string;
  started_at: Ts;
  ended_at: Ts | null;
  created_at: Generated<Date>;
}

export interface LocationPointsTable {
  id: string;
  rep_id: string;
  shift_id: string | null;
  recorded_at: Ts;
  location: Geo;
  accuracy_m: number | null;
  speed_mps: number | null;
  battery_pct: number | null;
  is_mocked: boolean;
}

export interface RepLastLocationTable {
  rep_id: string;
  recorded_at: Ts;
  location: Geo;
  accuracy_m: number | null;
  battery_pct: number | null;
}

export interface TrackingEventsTable {
  id: string;
  rep_id: string;
  kind: string;
  occurred_at: Ts;
  detail: Json | null;
}

export interface AuditLogTable {
  id: Generated<string>;
  table_name: string;
  row_id: string;
  action: string;
  changed: Json;
  actor_id: string;
  at: Generated<Date>;
}

export interface ProcessedOpsTable {
  op_id: string;
  user_id: string;
  processed_at: Generated<Date>;
  result: Json | null;
}

export interface AppVersionsTable {
  platform: 'ios' | 'windows' | 'android';
  latest: string;
  min_supported: string;
  download_url: string | null;
  notes: string | null;
  field_ts: Json;
  updated_at: Ts;
  server_seq: Seq;
}

export interface SettingsTable {
  key: string;
  value: ColumnType<string, string | number, string | number>;
  field_ts: Json;
  updated_at: Ts;
  server_seq: Seq;
}

export interface DB {
  users: UsersTable;
  refresh_tokens: RefreshTokensTable;
  territories: TerritoriesTable;
  user_territories: UserTerritoriesTable;
  lookup_options: LookupOptionsTable;
  stores: StoresTable;
  store_contacts: StoreContactsTable;
  visits: VisitsTable;
  photos: PhotosTable;
  tasks: TasksTable;
  targets: TargetsTable;
  shifts: ShiftsTable;
  location_points: LocationPointsTable;
  rep_last_location: RepLastLocationTable;
  tracking_events: TrackingEventsTable;
  audit_log: AuditLogTable;
  processed_ops: ProcessedOpsTable;
  app_versions: AppVersionsTable;
  settings: SettingsTable;
}
