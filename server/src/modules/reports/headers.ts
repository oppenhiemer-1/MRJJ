export type Lang = 'ar' | 'en';

interface Headers {
  repPerformance: string[];
  coverage: string[];
  classification: string[];
  durations: string[];
  stale: string[];
  targets: string[];
  metric: Record<'new_stores' | 'visits', string>;
  period: Record<'daily' | 'weekly' | 'monthly', string>;
}

export const HEADERS: Record<Lang, Headers> = {
  ar: {
    repPerformance: ['المندوب', 'المنطقة', 'متاجر جديدة', 'الزيارات', 'متوسط مدة الزيارة (د)', 'متوسط التعاون', 'ساعات المناوبة', 'المسافة (كم)', 'المهام المكتملة', 'تحقيق الهدف %'],
    coverage: ['المنطقة', 'المحافظة', 'المتاجر', 'تمت زيارتها', 'النسبة %'],
    classification: ['الحجم', 'الفئة', 'المتاجر', 'مرجعي', 'لديه مستودع'],
    durations: ['المندوب', 'الزيارات', 'المتوسط (د)', 'الوسيط (د)', 'أقل من 5', '5–15', '15–30', '30–60', 'أكثر من 60', 'أغلقت تلقائياً'],
    stale: ['المتجر', 'المنطقة', 'المندوب', 'الحجم', 'آخر زيارة', 'أيام منذ الزيارة'],
    targets: ['المندوب', 'المقياس', 'الفترة', 'الهدف', 'المحقق', 'النسبة %', 'بداية الفترة', 'نهاية الفترة'],
    metric: { new_stores: 'متاجر جديدة', visits: 'زيارات' },
    period: { daily: 'يومي', weekly: 'أسبوعي', monthly: 'شهري' },
  },
  en: {
    repPerformance: ['Rep', 'Territory', 'New stores', 'Visits', 'Avg visit (min)', 'Avg cooperation', 'Shift hours', 'Distance (km)', 'Tasks done', 'Target %'],
    coverage: ['Territory', 'Governorate', 'Stores', 'Visited', 'Coverage %'],
    classification: ['Size', 'Category', 'Stores', 'Benchmark', 'With warehouse'],
    durations: ['Rep', 'Visits', 'Average (min)', 'Median (min)', 'Under 5', '5–15', '15–30', '30–60', 'Over 60', 'Auto-closed'],
    stale: ['Store', 'Territory', 'Rep', 'Size', 'Last visit', 'Days since visit'],
    targets: ['Rep', 'Metric', 'Period', 'Target', 'Achieved', 'Progress %', 'Period start', 'Period end'],
    metric: { new_stores: 'New stores', visits: 'Visits' },
    period: { daily: 'Daily', weekly: 'Weekly', monthly: 'Monthly' },
  },
};
