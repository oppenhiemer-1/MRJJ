/**
 * Field-level last-writer-wins (MRJ_PLAN.md section 8).
 * A field is applied when the incoming client_updated_at is strictly later than the
 * timestamp of the last write to that field. Ties keep the server value.
 * Fields never written through an op fall back to the row's updated_at.
 */
export function acceptedFields(
  incoming: readonly string[],
  fieldTs: Readonly<Record<string, string>>,
  rowUpdatedAt: string | null,
  clientUpdatedAt: string,
): string[] {
  if (rowUpdatedAt === null) return [...incoming];
  const client = Date.parse(clientUpdatedAt);
  return incoming.filter((f) => {
    const last = fieldTs[f] ?? rowUpdatedAt;
    return client > Date.parse(last);
  });
}

/** Drop fields the actor may not write; returns the kept field names and the ignored ones. */
export function stripRestricted(
  fields: Readonly<Record<string, unknown>>,
  restricted: readonly string[],
  actorMayWrite: boolean,
): { kept: Record<string, unknown>; ignored: string[] } {
  if (actorMayWrite) return { kept: { ...fields }, ignored: [] };
  const kept: Record<string, unknown> = {};
  const ignored: string[] = [];
  for (const [k, v] of Object.entries(fields)) {
    if (restricted.includes(k)) ignored.push(k);
    else kept[k] = v;
  }
  return { kept, ignored };
}

const ISO = /^\d{4}-\d{2}-\d{2}T/;

/** Value equality for audit diffs: timestamps compare by instant, objects by JSON. */
export function sameValue(a: unknown, b: unknown): boolean {
  if (typeof a === 'string' && typeof b === 'string' && ISO.test(a) && ISO.test(b)) {
    return Date.parse(a) === Date.parse(b);
  }
  if (typeof a === 'number' && typeof b === 'string') return String(a) === b;
  if (typeof a === 'string' && typeof b === 'number') return a === String(b);
  return JSON.stringify(a ?? null) === JSON.stringify(b ?? null);
}
