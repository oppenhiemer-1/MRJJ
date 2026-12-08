import type { Database } from '../db/index.js';

export type Role = 'rep' | 'supervisor' | 'admin';

export interface Actor {
  id: string;
  role: Role;
}

export const isManager = (a: Actor) => a.role === 'supervisor' || a.role === 'admin';

/**
 * Reps a supervisor manages (plus the supervisor themself). Admin: null = unrestricted.
 * A rep's "team" is just themself.
 */
export async function teamRepIds(db: Database, actor: Actor): Promise<string[] | null> {
  if (actor.role === 'admin') return null;
  if (actor.role === 'rep') return [actor.id];
  const rows = await db.selectFrom('users').select('id').where('supervisor_id', '=', actor.id).execute();
  return [actor.id, ...rows.map((r) => r.id)];
}

/** Territories visible to the actor. Admin: null = all. */
export async function visibleTerritoryIds(db: Database, actor: Actor): Promise<string[] | null> {
  const team = await teamRepIds(db, actor);
  if (team === null) return null;
  const rows = await db
    .selectFrom('user_territories')
    .select('territory_id')
    .distinct()
    .where('user_id', 'in', team)
    .execute();
  return rows.map((r) => r.territory_id);
}
