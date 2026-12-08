/**
 * Iraqi mobile numbers: accept 07XXXXXXXXX or +9647XXXXXXXXX (spaces/dashes ignored),
 * return the normalized +9647XXXXXXXXX form, or null when invalid.
 */
export function normalizePhone(input: string): string | null {
  const s = input.replace(/[\s-]/g, '').replace(/[٠-٩]/g, (d) => String(d.charCodeAt(0) - 0x0660));
  const local = /^07(\d{9})$/.exec(s);
  if (local) return `+9647${local[1]}`;
  const intl = /^\+9647(\d{9})$/.exec(s);
  if (intl) return `+9647${intl[1]}`;
  return null;
}
