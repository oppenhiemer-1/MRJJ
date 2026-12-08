import { z } from 'zod';
import { badRequest } from './errors.js';

export const MAX_PAGE = 500;

export const PageQuery = z.object({
  limit: z.coerce.number().int().min(1).max(MAX_PAGE).default(100),
  cursor: z.string().max(1000).optional(),
});

/** Keyset cursor: the sort value and id of the last row of the previous page. */
export interface Cursor {
  v: string | number | boolean | null;
  id: string;
}

export const encodeCursor = (c: Cursor): string => Buffer.from(JSON.stringify(c)).toString('base64url');

export function decodeCursor(raw: string | undefined): Cursor | null {
  if (!raw) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(raw, 'base64url').toString('utf8'));
    const c = z
      .object({ v: z.union([z.string(), z.number(), z.boolean(), z.null()]), id: z.string().uuid() })
      .parse(parsed);
    return c;
  } catch {
    throw badRequest('invalid_cursor', 'Invalid cursor');
  }
}

/** Splits limit+1 fetched rows into a page and the next cursor. */
export function pageOf<T extends { id: string }>(
  rows: T[],
  limit: number,
  sortValue: (row: T) => Cursor['v'],
): { items: T[]; next_cursor: string | null } {
  const items = rows.slice(0, limit);
  const last = items[items.length - 1];
  const next = rows.length > limit && last ? encodeCursor({ v: sortValue(last), id: last.id }) : null;
  return { items, next_cursor: next };
}
