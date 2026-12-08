import ExcelJS from 'exceljs';
import type { Database } from '../../db/index.js';
import { decodeCursor, type Cursor } from '../../lib/paging.js';
import type { StoreFilters } from './filters.js';
import { listStores } from './queries.js';

type Lang = 'ar' | 'en';

const HEADERS: Record<Lang, string[]> = {
  ar: ['اسم المتجر', 'الحالة', 'الحجم', 'الفئة', 'المنطقة', 'المندوب', 'الهاتف', 'العنوان', 'متجر مرجعي', 'مستودع', 'التقييم', 'خط العرض', 'خط الطول', 'تاريخ الإضافة', 'آخر زيارة'],
  en: ['Store name', 'Status', 'Size', 'Category', 'Territory', 'Rep', 'Phone', 'Address', 'Benchmark', 'Warehouse', 'Rating', 'Latitude', 'Longitude', 'Created at', 'Last visit'],
};
const STATUS: Record<Lang, Record<string, string>> = {
  ar: { pending: 'قيد المراجعة', approved: 'معتمد', rejected: 'مرفوض' },
  en: { pending: 'Pending', approved: 'Approved', rejected: 'Rejected' },
};
const YES: Record<Lang, [string, string]> = { ar: ['نعم', 'لا'], en: ['Yes', 'No'] };

/** Generic workbook writer used by the stores export and every report. */
export async function buildWorkbook(sheetName: string, headers: string[], rows: (string | number | Date | null)[][], rtl: boolean): Promise<Buffer> {
  const wb = new ExcelJS.Workbook();
  const ws = wb.addWorksheet(sheetName, { views: [{ rightToLeft: rtl, state: 'frozen', ySplit: 1 }] });
  ws.addRow(headers).font = { bold: true };
  for (const r of rows) ws.addRow(r);
  ws.columns.forEach((c) => { c.width = 18; });
  return Buffer.from(await wb.xlsx.writeBuffer());
}

export async function exportStoresXlsx(db: Database, f: StoreFilters, visible: string[] | null, lang: Lang): Promise<Buffer> {
  const lookups = await db.selectFrom('lookup_options').select(['kind', 'code', 'label_ar', 'label_en']).execute();
  const label = (kind: string, code: string) => {
    const l = lookups.find((x) => x.kind === kind && x.code === code);
    return l ? (lang === 'ar' ? l.label_ar : l.label_en) : code;
  };
  const out: (string | number | Date | null)[][] = [];
  let cursor: Cursor | null = null;
  // Walk the whole filtered set with keyset pages; nothing is fetched unbounded.
  for (;;) {
    const page = await listStores(db, f, visible, 'created_at', 'desc', 500, cursor);
    for (const s of page.items) {
      out.push([
        s.name, STATUS[lang][s.status] ?? s.status, label('store_size', s.size_code), label('store_category', s.category_code),
        lang === 'ar' ? s.territory_name_ar : (s.territory_name_en ?? s.territory_name_ar), s.rep_name, s.phone, s.address,
        s.is_benchmark ? YES[lang][0] : YES[lang][1], s.has_warehouse ? YES[lang][0] : YES[lang][1], s.business_rating,
        s.lat, s.lng, s.created_at, s.last_visit_at,
      ]);
    }
    if (!page.next_cursor) break;
    cursor = decodeCursor(page.next_cursor);
  }
  return buildWorkbook(lang === 'ar' ? 'المتاجر' : 'Stores', HEADERS[lang], out, lang === 'ar');
}
