import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { distanceM, trigramSimilarity } from '../src/lib/geo.js';
import { decodeCursor, encodeCursor } from '../src/lib/paging.js';
import { normalizePhone } from '../src/lib/phone.js';
import { privacyPage } from '../src/modules/privacy/routes.js';
import { PRIVACY_TEXT } from '../src/modules/privacy/text.js';
import { acceptedFields, sameValue, stripRestricted } from '../src/modules/sync/merge.js';

describe('phone normalisation (plan 6)', () => {
  it('accepts the local 07 form', () => expect(normalizePhone('07701234567')).toBe('+9647701234567'));
  it('accepts the international form', () => expect(normalizePhone('+9647701234567')).toBe('+9647701234567'));
  it('ignores spaces and dashes', () => expect(normalizePhone('0770 123-4567')).toBe('+9647701234567'));
  it('accepts Arabic-Indic digits', () => expect(normalizePhone('٠٧٧٠١٢٣٤٥٦٧')).toBe('+9647701234567'));
  it.each(['0770123456', '077012345678', '+9640701234567', '06701234567', '9647701234567', 'abc', ''])('rejects %s', (p) =>
    expect(normalizePhone(p)).toBeNull());
});

describe('field-level last-writer-wins (plan 8)', () => {
  const row = '2026-01-01T10:00:00.000Z';
  it('applies everything to a new row', () => expect(acceptedFields(['a', 'b'], {}, null, row)).toEqual(['a', 'b']));
  it('applies a strictly newer write', () => expect(acceptedFields(['a'], { a: row }, row, '2026-01-01T10:00:00.001Z')).toEqual(['a']));
  it('keeps the server value on a tie', () => expect(acceptedFields(['a'], { a: row }, row, row)).toEqual([]));
  it('rejects an older write', () => expect(acceptedFields(['a'], { a: row }, row, '2026-01-01T09:59:59Z')).toEqual([]));
  it('decides per field', () => {
    const ts = { a: '2026-01-01T12:00:00Z', b: '2026-01-01T08:00:00Z' };
    expect(acceptedFields(['a', 'b'], ts, row, '2026-01-01T11:00:00Z')).toEqual(['b']);
  });
  it('falls back to the row timestamp for fields never written by an op', () =>
    expect(acceptedFields(['c'], {}, row, '2026-01-01T09:00:00Z')).toEqual([]));
  it('compares instants, not strings, across offsets', () =>
    expect(acceptedFields(['a'], { a: '2026-01-01T13:00:00+03:00' }, row, '2026-01-01T10:00:01Z')).toEqual(['a']));
});

describe('restricted fields', () => {
  it('strips manager-only fields for reps', () => {
    const r = stripRestricted({ name: 'x', status: 'approved' }, ['status'], false);
    expect(r.kept).toEqual({ name: 'x' });
    expect(r.ignored).toEqual(['status']);
  });
  it('keeps them for managers', () => expect(stripRestricted({ status: 'approved' }, ['status'], true).kept).toEqual({ status: 'approved' }));
});

describe('audit value equality', () => {
  it('treats equal instants as equal', () => expect(sameValue('2026-01-01T10:00:00Z', '2026-01-01T13:00:00+03:00')).toBe(true));
  it('compares numbers with numeric strings', () => expect(sameValue(5, '5')).toBe(true));
  it('compares objects structurally', () => expect(sameValue({ lat: 1, lng: 2 }, { lat: 1, lng: 2 })).toBe(true));
  it('detects changes', () => expect(sameValue('a', 'b')).toBe(false));
});

describe('duplicate detection primitives', () => {
  it('measures metres with haversine', () => {
    const d = distanceM({ lat: 33.3, lng: 44.4 }, { lat: 33.3002, lng: 44.4 });
    expect(d).toBeGreaterThan(21);
    expect(d).toBeLessThan(23);
  });
  it('scores near-identical names above the 0.6 default threshold', () =>
    expect(trigramSimilarity('أسواق النخيل', 'اسواق النخيل')).toBeGreaterThan(0.6));
  it('scores identical names as 1', () => expect(trigramSimilarity('Market Tigris', 'market tigris')).toBe(1));
  it('scores unrelated names low', () => expect(trigramSimilarity('بقالة البركة', 'سوبرماركت دجلة')).toBeLessThan(0.2));
});

describe('keyset cursors', () => {
  it('round-trips', () => {
    const c = { v: '2026-01-01T00:00:00Z', id: '7d0f0f7e-8a2e-4d0f-9c11-0a1b2c3d4e5f' };
    expect(decodeCursor(encodeCursor(c))).toEqual(c);
  });
  it('rejects garbage', () => expect(() => decodeCursor('not-a-cursor')).toThrow());
});

describe('public privacy page (plan 14)', () => {
  const arb = (lang: string) => {
    const all = JSON.parse(readFileSync(new URL(`../../app/lib/core/l10n/app_${lang}.arb`, import.meta.url), 'utf8')) as Record<string, string>;
    return Object.fromEntries(Object.entries(all).filter(([k]) => /^privacy[A-Z]/.test(k)));
  };
  it.each(['ar', 'en'] as const)('uses the same %s text as the app', (lang) => expect(PRIVACY_TEXT[lang]).toEqual(arb(lang)));
  it('renders every section, escaped, with bullets as a list', () => {
    const html = privacyPage('ar');
    expect(html).toContain('<html lang="ar" dir="rtl">');
    for (const [k, v] of Object.entries(PRIVACY_TEXT.ar)) if (k.endsWith('Title')) expect(html).toContain(v);
    expect(html).toContain('<li>');
    expect(html).not.toContain('• ');
    expect(privacyPage('en')).toContain('<html lang="en" dir="ltr">');
  });
});
