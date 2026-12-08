# 05b · المهام / مهمة جديدة (tasks_new_modal) — frame 3:1328

Underlying page = tasks screen, identical to tasks.md (nodes 3:1345…; sidebar active **المهام**). Screenshot: tasks_new_modal.png. No assets.

## Modal backdrop 3:1400 — 1440x900 (covers sidebar + top bar too)
Black overlay ≈ #000000 @ 72% opacity (sampled from render: #231F20 → #0A0909; Figma call quota hit, exact value unverified).

## Modal / New task 3:1401 — 500x656, centered (x470, y122 in frame)
bg #2E2A2B, border 1 #3D393A, radius 14, padding 24 V / 28 H, column gap 16, end-aligned. Content width 444.

1. Heading (444x38, row space-between, bottom): right "مهمة جديدة" Cairo Black 24 / lh38 #FFFFFF; left close "×" Cairo Regular 24 / lh38 #C9C8C8 (closes modal).
2. Subtitle "حدد التفاصيل وأسند المهمة إلى أحد المندوبين" Regular 12 / lh19 #C9C8C8.
3. Form fields — each: column gap 4, end; label SemiBold 12 / lh19 #C9C8C8; field bg #3D393A, radius 10, height 44, px14, content right-aligned, value Regular 13 / lh21 #FFFFFF.
   - "عنوان المهمة" (444x72) — text input, value "تحديث صور أسواق النخيل"
   - "المندوب المسؤول" (444x72) — dropdown, value "أحمد علي  ⌄"
   - Date and priority row (444x76, row gap 10, two 216-wide columns). RTL: right = "تاريخ الاستحقاق", left = "الأولوية". Fields 216x44, pr12, value Regular 12 / lh19:
     - تاريخ الاستحقاق: "٠٨ / ١٢ / ٢٠٢٦  ◷" #FFFFFF (date picker)
     - الأولوية: "عالية  ●" #E5484D (dropdown; colour follows priority: high #E5484D, medium #FFF100, normal #C9C8C8)
   - "المتجر المرتبط" (444x72) — dropdown, "أسواق النخيل · الكرادة  ⌄"
   - "وصف المهمة" (444x96) — multiline field 444x68, value "يرجى تصوير الواجهة وثلاجة العرض بوضوح." (vertically centered in design)
4. Actions (444x44, row space-between): left Button/Secondary "إلغاء" 130x44; right Button/Primary "إنشاء المهمة" 145x44 (bg #FFF100, shadow 3,3,0 #000, SemiBold 14/23 #111011).

Interactions: × / إلغاء / backdrop → close; إنشاء المهمة → validate & create task, card appears in the assigned rep's column.
