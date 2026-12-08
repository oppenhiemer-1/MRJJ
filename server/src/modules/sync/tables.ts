import { z } from 'zod';
import type { Transaction } from 'kysely';
import type { DB } from '../../db/types.js';
import { type Actor, isManager, teamRepIds, visibleTerritoryIds } from '../../lib/actor.js';
import { forbidden, badRequest } from '../../lib/errors.js';
import { LatLng } from '../../lib/geo.js';
import { normalizePhone } from '../../lib/phone.js';

export type Tx = Transaction<DB>;
export type Row = Record<string, unknown>;

export interface AuthContext {
  tx: Tx;
  actor: Actor;
  before: Row | null;
  /** Row as it will look after the write (before merged with accepted fields). */
  after: Row;
}

export interface TableDef {
  table: SyncTableName;
  key: string;
  /** Writable fields. Validated with .partial() for updates, full required set for inserts. */
  schema: z.ZodObject<z.ZodRawShape>;
  required: readonly string[];
  geo: readonly string[];
  /** Fields only supervisors/admins may write (ignored when a rep sends them). */
  managerOnly: readonly string[];
  /** Fields never echoed into audit_log values. */
  secret: readonly string[];
  /** Virtual fields handled by afterWrite, not stored as columns. */
  virtual: readonly string[];
  createdBy: string | null;
  updatedBy: string | null;
  hasCreatedAt: boolean;
  hasDeletedAt: boolean;
  normalize?: (fields: Row, actor: Actor, before: Row | null) => Row;
  authorize: (ctx: AuthContext) => Promise<void>;
  afterWrite?: (tx: Tx, rowId: string, fields: Row) => Promise<void>;
}

export const SYNC_TABLES = [
  'users', 'territories', 'lookup_options', 'stores', 'store_contacts', 'visits',
  'photos', 'tasks', 'targets', 'app_versions', 'settings',
] as const;
export type SyncTableName = (typeof SYNC_TABLES)[number];

const uuid = z.string().uuid();
const ts = z.string().datetime({ offset: true });
const date = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const text = (max = 500) => z.string().trim().max(max);

const requireAdmin = async ({ actor }: AuthContext) => {
  if (actor.role !== 'admin') throw forbidden('Admin only');
};

async function assertStoreVisible(tx: Tx, actor: Actor, storeId: unknown) {
  if (typeof storeId !== 'string') throw badRequest('invalid_store', 'store_id required');
  const store = await tx.selectFrom('stores').select('territory_id').where('id', '=', storeId).executeTakeFirst();
  if (!store) throw badRequest('invalid_store', 'Store does not exist');
  await assertTerritoryVisible(tx, actor, store.territory_id);
}

async function assertTerritoryVisible(tx: Tx, actor: Actor, territoryId: unknown) {
  if (typeof territoryId !== 'string') throw badRequest('invalid_territory', 'territory_id required');
  const visible = await visibleTerritoryIds(tx, actor);
  if (visible !== null && !visible.includes(territoryId)) throw forbidden('Territory outside your scope');
}

async function assertInTeam(tx: Tx, actor: Actor, userId: unknown) {
  if (typeof userId !== 'string') throw badRequest('invalid_user', 'user required');
  const team = await teamRepIds(tx, actor);
  if (team !== null && !team.includes(userId)) throw forbidden('User outside your team');
}

const users: TableDef = {
  table: 'users',
  key: 'id',
  schema: z.object({
    username: z.string().trim().min(3).max(64).regex(/^[a-zA-Z0-9._-]+$/),
    password_hash: z.string().min(20),
    full_name: text(120).min(1),
    phone: text(20).nullable(),
    role: z.enum(['rep', 'supervisor', 'admin']),
    supervisor_id: uuid.nullable(),
    is_active: z.boolean(),
    bound_device_id: text(200).nullable(),
    territory_ids: z.array(uuid).max(1000),
  }),
  required: ['username', 'password_hash', 'full_name', 'role'],
  geo: [],
  managerOnly: [],
  secret: ['password_hash'],
  virtual: ['territory_ids'],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: false,
  normalize: (f) => {
    if (typeof f['phone'] === 'string' && f['phone'] !== '') {
      const p = normalizePhone(f['phone']);
      if (!p) throw badRequest('invalid_phone', 'Phone must be 07XXXXXXXXX or +9647XXXXXXXXX');
      return { ...f, phone: p };
    }
    return f;
  },
  authorize: requireAdmin,
  afterWrite: async (tx, rowId, f) => {
    const ids = f['territory_ids'];
    if (!Array.isArray(ids)) return;
    await tx.deleteFrom('user_territories').where('user_id', '=', rowId).execute();
    if (ids.length > 0) {
      await tx
        .insertInto('user_territories')
        .values(ids.map((t) => ({ user_id: rowId, territory_id: String(t) })))
        .execute();
    }
  },
};

const territories: TableDef = {
  table: 'territories',
  key: 'id',
  schema: z.object({
    name_ar: text(120).min(1),
    name_en: text(120).nullable(),
    governorate: text(60).min(1),
  }),
  required: ['name_ar', 'governorate'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: true,
  authorize: requireAdmin,
};

const lookupOptions: TableDef = {
  table: 'lookup_options',
  key: 'id',
  schema: z.object({
    kind: z.enum(['store_size', 'store_category', 'contact_role']),
    code: z.string().trim().min(1).max(40).regex(/^[a-z0-9_]+$/),
    label_ar: text(80).min(1),
    label_en: text(80).min(1),
    hint_ar: text(200).nullable(),
    hint_en: text(200).nullable(),
    sort_order: z.number().int().min(0).max(10000),
    is_active: z.boolean(),
  }),
  required: ['kind', 'code', 'label_ar', 'label_en'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: false,
  hasDeletedAt: false,
  authorize: requireAdmin,
};

const STORE_REVIEW_FIELDS = ['status', 'reviewed_by', 'reviewed_at', 'review_note', 'merged_into', 'owner_rep_id'] as const;

const stores: TableDef = {
  table: 'stores',
  key: 'id',
  schema: z.object({
    name: text(160).min(1),
    territory_id: uuid,
    address: text(300).nullable(),
    location: LatLng,
    gps_accuracy_m: z.number().min(0).max(10000).nullable(),
    location_adjusted_manually: z.boolean(),
    size_code: z.string().min(1).max(40),
    category_code: z.string().min(1).max(40),
    has_warehouse: z.boolean(),
    is_benchmark: z.boolean(),
    business_rating: z.number().int().min(1).max(5).nullable(),
    notes: text(2000).nullable(),
    status: z.enum(['pending', 'approved', 'rejected']),
    reviewed_by: uuid.nullable(),
    reviewed_at: ts.nullable(),
    review_note: text(500).nullable(),
    merged_into: uuid.nullable(),
    owner_rep_id: uuid,
  }),
  required: ['name', 'territory_id', 'location', 'size_code', 'category_code', 'owner_rep_id'],
  geo: ['location'],
  managerOnly: STORE_REVIEW_FIELDS,
  secret: [],
  virtual: [],
  createdBy: 'created_by',
  updatedBy: 'updated_by',
  hasCreatedAt: true,
  hasDeletedAt: true,
  normalize: (f, actor, before) => (actor.role === 'rep' && before === null ? { ...f, owner_rep_id: actor.id } : f),
  authorize: async ({ tx, actor, before, after }) => {
    if (before) await assertTerritoryVisible(tx, actor, before['territory_id']);
    await assertTerritoryVisible(tx, actor, after['territory_id']);
    if (isManager(actor) && after['owner_rep_id'] !== before?.['owner_rep_id']) {
      await assertInTeam(tx, actor, after['owner_rep_id']);
    }
  },
};

const storeContacts: TableDef = {
  table: 'store_contacts',
  key: 'id',
  schema: z.object({
    store_id: uuid,
    full_name: text(120).min(1),
    phone: z.string().min(1).max(20),
    role_code: z.string().min(1).max(40),
    is_primary: z.boolean(),
  }),
  required: ['store_id', 'full_name', 'phone', 'role_code'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: 'created_by',
  updatedBy: 'updated_by',
  hasCreatedAt: true,
  hasDeletedAt: true,
  normalize: (f) => {
    if (typeof f['phone'] !== 'string') return f;
    const p = normalizePhone(f['phone']);
    if (!p) throw badRequest('invalid_phone', 'Phone must be 07XXXXXXXXX or +9647XXXXXXXXX');
    return { ...f, phone: p };
  },
  authorize: async ({ tx, actor, before, after }) => {
    if (before) await assertStoreVisible(tx, actor, before['store_id']);
    await assertStoreVisible(tx, actor, after['store_id']);
  },
};

const visits: TableDef = {
  table: 'visits',
  key: 'id',
  schema: z.object({
    store_id: uuid,
    rep_id: uuid,
    check_in_at: ts,
    check_in_location: LatLng,
    check_in_accuracy_m: z.number().min(0).nullable(),
    check_in_distance_m: z.number().min(0).nullable(),
    check_out_at: ts.nullable(),
    check_out_location: LatLng.nullable(),
    cooperation_level: z.number().int().min(1).max(5).nullable(),
    summary: text(2000).nullable(),
    auto_closed: z.boolean(),
  }),
  required: ['store_id', 'rep_id', 'check_in_at', 'check_in_location'],
  geo: ['check_in_location', 'check_out_location'],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: true,
  normalize: (f, actor) => (actor.role === 'rep' ? { ...f, rep_id: actor.id } : f),
  authorize: async ({ tx, actor, after }) => {
    await assertStoreVisible(tx, actor, after['store_id']);
    await assertInTeam(tx, actor, after['rep_id']);
  },
};

const photos: TableDef = {
  table: 'photos',
  key: 'id',
  schema: z.object({
    store_id: uuid,
    visit_id: uuid.nullable(),
    kind: z.enum(['storefront', 'interior', 'other']),
    storage_key: z.string().max(300).nullable(),
    width: z.number().int().min(1).nullable(),
    height: z.number().int().min(1).nullable(),
    bytes: z.number().int().min(1).nullable(),
    taken_at: ts,
    taken_location: LatLng.nullable(),
  }),
  required: ['store_id', 'kind', 'taken_at'],
  geo: ['taken_location'],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: 'created_by',
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: true,
  authorize: async ({ tx, actor, before, after }) => {
    if (before) await assertStoreVisible(tx, actor, before['store_id']);
    await assertStoreVisible(tx, actor, after['store_id']);
  },
};

const tasks: TableDef = {
  table: 'tasks',
  key: 'id',
  schema: z.object({
    type: z.enum(['visit_store', 'cover_territory', 'update_store']),
    title: text(160).min(1),
    description: text(2000).nullable(),
    assigned_to: uuid,
    assigned_by: uuid,
    store_id: uuid.nullable(),
    territory_id: uuid.nullable(),
    priority: z.enum(['low', 'normal', 'high']),
    due_date: date.nullable(),
    status: z.enum(['open', 'done', 'cancelled']),
    completed_at: ts.nullable(),
    completed_visit_id: uuid.nullable(),
  }),
  required: ['type', 'title', 'assigned_to', 'assigned_by'],
  geo: [],
  managerOnly: ['type', 'title', 'description', 'assigned_to', 'assigned_by', 'store_id', 'territory_id', 'priority', 'due_date'],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: true,
  normalize: (f, actor, before) => (before === null && isManager(actor) ? { ...f, assigned_by: actor.id } : f),
  authorize: async ({ tx, actor, before, after }) => {
    if (actor.role === 'rep') {
      if (before === null || before['assigned_to'] !== actor.id) throw forbidden('Reps may only update their own tasks');
      return;
    }
    if (before) await assertInTeam(tx, actor, before['assigned_to']);
    await assertInTeam(tx, actor, after['assigned_to']);
    if (after['store_id']) await assertStoreVisible(tx, actor, after['store_id']);
    if (after['territory_id']) await assertTerritoryVisible(tx, actor, after['territory_id']);
  },
};

const targets: TableDef = {
  table: 'targets',
  key: 'id',
  schema: z.object({
    user_id: uuid,
    metric: z.enum(['new_stores', 'visits']),
    period: z.enum(['daily', 'weekly', 'monthly']),
    target_value: z.number().int().min(1).max(100000),
    starts_on: date,
    ends_on: date.nullable(),
  }),
  required: ['user_id', 'metric', 'period', 'target_value', 'starts_on'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: 'created_by',
  updatedBy: null,
  hasCreatedAt: true,
  hasDeletedAt: true,
  authorize: async ({ tx, actor, before, after }) => {
    if (!isManager(actor)) throw forbidden('Managers only');
    if (before) await assertInTeam(tx, actor, before['user_id']);
    await assertInTeam(tx, actor, after['user_id']);
  },
};

const appVersions: TableDef = {
  table: 'app_versions',
  key: 'platform',
  schema: z.object({
    latest: z.string().regex(/^\d+\.\d+\.\d+$/),
    min_supported: z.string().regex(/^\d+\.\d+\.\d+$/),
    download_url: z.string().url().max(500).nullable(),
    notes: text(1000).nullable(),
  }),
  required: ['latest', 'min_supported'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: false,
  hasDeletedAt: false,
  authorize: requireAdmin,
};

const settings: TableDef = {
  table: 'settings',
  key: 'key',
  schema: z.object({ value: z.number().min(0).max(100000) }),
  required: ['value'],
  geo: [],
  managerOnly: [],
  secret: [],
  virtual: [],
  createdBy: null,
  updatedBy: null,
  hasCreatedAt: false,
  hasDeletedAt: false,
  authorize: requireAdmin,
};

export const TABLES: Record<SyncTableName, TableDef> = {
  users,
  territories,
  lookup_options: lookupOptions,
  stores,
  store_contacts: storeContacts,
  visits,
  photos,
  tasks,
  targets,
  app_versions: appVersions,
  settings,
};
