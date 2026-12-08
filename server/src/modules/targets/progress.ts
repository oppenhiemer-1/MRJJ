import { sql } from 'kysely';
import type { Database } from '../../db/index.js';

export interface TargetProgress {
  id: string;
  user_id: string;
  user_name: string;
  metric: 'new_stores' | 'visits';
  period: 'daily' | 'weekly' | 'monthly';
  target_value: number;
  starts_on: string;
  ends_on: string | null;
  period_start: Date;
  period_end: Date;
  achieved: number;
  pct: number;
}

/**
 * Achieved vs target for the current period of every active target of the given users
 * (null = all users). Periods use Iraq local time; weeks start on Saturday.
 */
export async function targetProgress(db: Database, userIds: string[] | null, onDate?: string): Promise<TargetProgress[]> {
  const scope = userIds === null ? sql`true` : sql`tg.user_id = any(${userIds}::uuid[])`;
  const day = onDate ? sql`${onDate}::date` : sql`(now() at time zone 'Asia/Baghdad')::date`;
  const res = await sql<TargetProgress>`
    with w as (
      select tg.*, u.full_name as user_name,
        case tg.period
          when 'daily' then ${day}::timestamp
          when 'weekly' then (${day} - ((extract(dow from ${day})::int + 1) % 7))::timestamp
          else date_trunc('month', ${day}::timestamp)
        end as p_start
      from targets tg join users u on u.id = tg.user_id
      where tg.deleted_at is null and ${scope}
        and tg.starts_on <= ${day} and (tg.ends_on is null or tg.ends_on >= ${day})
    ), b as (
      select w.*,
        (w.p_start at time zone 'Asia/Baghdad') as period_start,
        ((w.p_start + case w.period when 'daily' then interval '1 day' when 'weekly' then interval '7 days' else interval '1 month' end)
          at time zone 'Asia/Baghdad') as period_end
      from w
    )
    select b.id, b.user_id, b.user_name, b.metric, b.period, b.target_value, b.starts_on, b.ends_on, b.period_start, b.period_end,
      case b.metric
        when 'new_stores' then (select count(*)::int from stores s where s.owner_rep_id = b.user_id and s.deleted_at is null
                                  and s.created_at >= b.period_start and s.created_at < b.period_end)
        else (select count(*)::int from visits v where v.rep_id = b.user_id and v.deleted_at is null
                and v.check_in_at >= b.period_start and v.check_in_at < b.period_end)
      end as achieved,
      0::float8 as pct
    from b
    order by b.user_name, b.id
    limit 5000`.execute(db);
  return res.rows.map((r) => ({ ...r, pct: r.target_value > 0 ? Math.round((r.achieved / r.target_value) * 1000) / 10 : 0 }));
}
