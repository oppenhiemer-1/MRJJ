-- MRJ initial schema (MRJ_PLAN.md section 6)
create extension if not exists postgis;
create extension if not exists pg_trgm;
create sequence if not exists global_sync_seq;

create or replace function set_server_seq() returns trigger language plpgsql as $$
begin
  new.server_seq := nextval('global_sync_seq');
  return new;
end $$;

-- users
create table users (
  id uuid primary key,
  username text unique not null,
  password_hash text not null,
  full_name text not null,
  phone text,
  role text not null check (role in ('rep','supervisor','admin')),
  supervisor_id uuid references users(id),
  is_active boolean not null default true,
  bound_device_id text,
  field_ts jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_seq bigint not null
);
create index on users (role, full_name, id);
create index on users (supervisor_id);

create table refresh_tokens (
  id uuid primary key,
  user_id uuid not null references users(id),
  token_hash text not null,
  device_id text not null,
  expires_at timestamptz not null,
  revoked_at timestamptz
);
create index on refresh_tokens (user_id);
create unique index on refresh_tokens (token_hash);

-- territories
create table territories (
  id uuid primary key,
  name_ar text not null,
  name_en text,
  governorate text not null,
  boundary geography(polygon,4326),
  field_ts jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  server_seq bigint not null
);
create table user_territories (
  user_id uuid references users(id),
  territory_id uuid references territories(id),
  primary key (user_id, territory_id)
);
create index on user_territories (territory_id);

-- lookups
create table lookup_options (
  id uuid primary key,
  kind text not null check (kind in ('store_size','store_category','contact_role')),
  code text not null,
  label_ar text not null,
  label_en text not null,
  hint_ar text,
  hint_en text,
  sort_order int not null default 0,
  is_active boolean not null default true,
  field_ts jsonb not null default '{}',
  updated_at timestamptz not null default now(),
  server_seq bigint not null,
  unique (kind, code)
);

-- stores
create table stores (
  id uuid primary key,
  name text not null,
  territory_id uuid not null references territories(id),
  address text,
  location geography(point,4326) not null,
  gps_accuracy_m real,
  location_adjusted_manually boolean not null default false,
  size_code text not null,
  category_code text not null,
  has_warehouse boolean not null default false,
  is_benchmark boolean not null default false,
  business_rating smallint check (business_rating between 1 and 5),
  notes text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  reviewed_by uuid references users(id),
  reviewed_at timestamptz,
  review_note text,
  merged_into uuid references stores(id),
  owner_rep_id uuid not null references users(id),
  field_ts jsonb not null default '{}',
  created_by uuid not null,
  updated_by uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on stores using gist (location);
create index on stores (territory_id);
create index on stores (server_seq);
create index on stores using gin (name gin_trgm_ops);
create index on stores (created_at desc, id);
create index on stores (name, id);
create index on stores (status, id);
create index on stores (owner_rep_id);

create table store_contacts (
  id uuid primary key,
  store_id uuid not null references stores(id),
  full_name text not null,
  phone text not null,
  role_code text not null,
  is_primary boolean not null default false,
  field_ts jsonb not null default '{}',
  created_by uuid not null,
  updated_by uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on store_contacts (phone);
create index on store_contacts (store_id);

create table visits (
  id uuid primary key,
  store_id uuid not null references stores(id),
  rep_id uuid not null references users(id),
  check_in_at timestamptz not null,
  check_in_location geography(point,4326) not null,
  check_in_accuracy_m real,
  check_in_distance_m real,
  check_out_at timestamptz,
  check_out_location geography(point,4326),
  cooperation_level smallint check (cooperation_level between 1 and 5),
  summary text,
  auto_closed boolean not null default false,
  field_ts jsonb not null default '{}',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on visits (store_id, check_in_at desc);
create index on visits (rep_id, check_in_at desc);
create index on visits (server_seq);
create index on visits (check_in_at);

create table photos (
  id uuid primary key,
  store_id uuid not null references stores(id),
  visit_id uuid references visits(id),
  kind text not null check (kind in ('storefront','interior','other')),
  storage_key text,
  width int, height int, bytes int,
  taken_at timestamptz not null,
  taken_location geography(point,4326),
  field_ts jsonb not null default '{}',
  created_by uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on photos (store_id);

create table tasks (
  id uuid primary key,
  type text not null check (type in ('visit_store','cover_territory','update_store')),
  title text not null,
  description text,
  assigned_to uuid not null references users(id),
  assigned_by uuid not null references users(id),
  store_id uuid references stores(id),
  territory_id uuid references territories(id),
  priority text not null default 'normal' check (priority in ('low','normal','high')),
  due_date date,
  status text not null default 'open' check (status in ('open','done','cancelled')),
  completed_at timestamptz,
  completed_visit_id uuid references visits(id),
  field_ts jsonb not null default '{}',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on tasks (assigned_to, status);
create index on tasks (created_at desc, id);

create table targets (
  id uuid primary key,
  user_id uuid not null references users(id),
  metric text not null check (metric in ('new_stores','visits')),
  period text not null check (period in ('daily','weekly','monthly')),
  target_value int not null check (target_value > 0),
  starts_on date not null,
  ends_on date,
  field_ts jsonb not null default '{}',
  created_by uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_seq bigint not null
);
create index on targets (user_id);

-- shifts and tracking (append-only)
create table shifts (
  id uuid primary key,
  rep_id uuid not null references users(id),
  started_at timestamptz not null,
  ended_at timestamptz,
  created_at timestamptz not null default now()
);
create index on shifts (rep_id, started_at desc);

create table location_points (
  id uuid not null,
  rep_id uuid not null,
  shift_id uuid,
  recorded_at timestamptz not null,
  location geography(point,4326) not null,
  accuracy_m real, speed_mps real, battery_pct smallint,
  is_mocked boolean not null default false,
  primary key (id, recorded_at)
) partition by range (recorded_at);
create index on location_points (rep_id, recorded_at desc);

create or replace function ensure_location_partition(month_start date) returns void language plpgsql as $$
declare
  s date := date_trunc('month', month_start)::date;
  e date := (date_trunc('month', month_start) + interval '1 month')::date;
  n text := 'location_points_' || to_char(s, 'YYYY_MM');
begin
  execute format('create table if not exists %I partition of location_points for values from (%L) to (%L)', n, s, e);
end $$;

select ensure_location_partition((now() - interval '4 months')::date);
select ensure_location_partition((now() - interval '3 months')::date);
select ensure_location_partition((now() - interval '2 months')::date);
select ensure_location_partition((now() - interval '1 months')::date);
select ensure_location_partition(now()::date);
select ensure_location_partition((now() + interval '1 months')::date);

create table rep_last_location (
  rep_id uuid primary key references users(id),
  recorded_at timestamptz not null,
  location geography(point,4326) not null,
  accuracy_m real,
  battery_pct smallint
);

create table tracking_events (
  id uuid primary key,
  rep_id uuid not null,
  kind text not null,
  occurred_at timestamptz not null,
  detail jsonb
);
create index on tracking_events (rep_id, occurred_at desc);

-- audit and idempotency
create table audit_log (
  id bigserial primary key,
  table_name text not null,
  row_id uuid not null,
  action text not null,
  changed jsonb not null,
  actor_id uuid not null,
  at timestamptz not null default now()
);
create index on audit_log (table_name, row_id);

create table processed_ops (
  op_id uuid primary key,
  user_id uuid not null,
  processed_at timestamptz not null default now(),
  result jsonb
);

create table app_versions (
  platform text primary key check (platform in ('ios','windows')),
  latest text not null,
  min_supported text not null,
  download_url text,
  notes text,
  field_ts jsonb not null default '{}',
  updated_at timestamptz not null default now(),
  server_seq bigint not null
);

-- server settings: thresholds delivered to clients (plan 13)
create table settings (
  key text primary key,
  value numeric not null,
  field_ts jsonb not null default '{}',
  updated_at timestamptz not null default now(),
  server_seq bigint not null
);

do $$
declare t text;
begin
  foreach t in array array['users','territories','lookup_options','stores','store_contacts','visits',
                           'photos','tasks','targets','app_versions','settings']
  loop
    execute format('create trigger %I before insert or update on %I for each row execute function set_server_seq()',
                   t || '_server_seq', t);
  end loop;
end $$;

-- seed data that is configuration, not demo data
insert into lookup_options (id, kind, code, label_ar, label_en, hint_ar, hint_en, sort_order) values
  ('00000000-0000-4000-8000-000000000101','store_size','large','كبير','Large','لديه مستودع','Has a warehouse',1),
  ('00000000-0000-4000-8000-000000000102','store_size','medium','متوسط','Medium','كبير بدون مستودع','Big, no warehouse',2),
  ('00000000-0000-4000-8000-000000000103','store_size','small','صغير','Small','متجر عادي','Regular store',3),
  ('00000000-0000-4000-8000-000000000201','store_category','category_a','الفئة أ','Category A',null,null,1),
  ('00000000-0000-4000-8000-000000000202','store_category','category_b','الفئة ب','Category B',null,null,2),
  ('00000000-0000-4000-8000-000000000203','store_category','category_c','الفئة ج','Category C',null,null,3),
  ('00000000-0000-4000-8000-000000000301','contact_role','owner','المالك','Owner',null,null,1),
  ('00000000-0000-4000-8000-000000000302','contact_role','manager','المدير','Manager',null,null,2),
  ('00000000-0000-4000-8000-000000000303','contact_role','employee','موظف','Employee',null,null,3);

insert into settings (key, value) values
  ('store_gps_accuracy_m', 25),
  ('duplicate_radius_m', 30),
  ('duplicate_name_similarity', 0.6),
  ('checkin_radius_m', 100),
  ('pin_max_move_m', 150),
  ('visit_auto_close_hours', 4),
  ('signal_lost_minutes', 10),
  ('tracking_min_accuracy_m', 100),
  ('stale_store_days', 30);

insert into app_versions (platform, latest, min_supported) values
  ('windows', '1.0.0', '1.0.0'),
  ('ios', '1.0.0', '1.0.0');
