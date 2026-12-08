# 05 · المهام (tasks) — frame 3:22

Sidebar active item: **المهام** (tasks). Page body 3:25 = 1208x820. Screenshot: tasks.png. No new assets (chips use existing chevron.svg at 14px).

## Page body 3:25
Column, padding T22 R28 B24 L28, gap 18.

### Page heading 3:1017 — 1152x60, row space-between, center
- Right: Title 3:1020 (column, end):
  - "المهام" Cairo Black 28 / lh45 #FFFFFF
  - "وزّع العمل، تابع التنفيذ، وحقق الأهداف" Regular 12 / lh19 #C9C8C8
- Left: Button/Primary 3:1018 "＋ مهمة جديدة" 145x44 (bg #FFF100, r12, shadow 3,3,0 #000, SemiBold 14/23 #111011) → opens new-task modal (see tasks_new_modal.md)

### Task filters 3:1023 — 1152x44, row space-between, bottom-aligned
- Left: summary "١١ مهمة مفتوحة  ·  مهمة واحدة متأخرة" Regular 12 / lh19 #C9C8C8 (metadata layer name says "١٢ مهمة مفتوحة · ٣ متأخرة"; rendered text is the former → computed from data)
- Right: Board controls 3:1025, row gap 10, bottom-aligned (visual L→R):
  - Chip/Filter "كل الأولويات ⌄" 112x36
  - Chip/Filter "هذا الأسبوع ⌄" 112x36
  - Chip/Filter "كل المناطق ⌄" 112x36
  - Button/Secondary "▦ عرض اللوحة" 130x44 (view toggle board/list)
  - Chip: bg #3D393A, r12, px16, gap 8, label SemiBold 12 / lh20 #C9C8C8 + chevron icon 14. Note: label text also contains "⌄" glyph (duplicate chevron in design) — use icon only.
  - Filters apply to the board: priority (عالية/متوسطة/عادية), date range, region (district).

### Tasks by assigned rep 3:1046 — 1152x638, row gap 18 (kanban by rep)
4 columns 274x638 each, bg #2E2A2B, radius 14, padding 16 V / 12 H, column gap 12, end-aligned. RTL order right→left: أحمد علي, مصطفى حسن, علي كاظم, حسين سعد.
- Column heading 250x40, row space-between, bottom-aligned:
  - Right: rep name Black 15 / lh24 white; district Regular 10 / lh16 #C9C8C8 below
  - Left: count Black 18 / lh29 #FFF100 (Arabic-Indic digits ٣/٢)
- Task card (component 3:1040) 250x145, bg #231F20, radius 12, padding 12/14, column gap 6, end; all text width 222:
  1. priority "● أولوية عالية|متوسطة|عادية" SemiBold 10 / lh16 — color high #E5484D, medium #FFF100, normal #C9C8C8
  2. title SemiBold 13 / lh21 #FFFFFF
  3. location "<district> · <store>" Regular 10 / lh16 #C9C8C8
  4. due "<when>  ◷" SemiBold 11 / lh18 #FFF100
  5. status "<status>  ·  ٢ مرفقات" Regular 10 / lh16 #C9C8C8 (status: لم تبدأ / قيد التنفيذ / متأخرة)
- Column footer: Button/Secondary 250x38 "＋ إضافة مهمة" (bg #3D393A r12, SemiBold 14/23 white) → new task modal with rep preselected.
- Data:
  - أحمد علي / الكرادة (٣): [عالية] تحديث صور أسواق النخيل · الكرادة · أسواق النخيل · اليوم، ١٢:٠٠ م · قيد التنفيذ | [متوسطة] متابعة طلب التوريد · الكرادة · ماركت الرافدين · اليوم، ٢:٣٠ م · لم تبدأ | [عادية] زيارة عميل جديد · الكرادة · بقالة البركة · اليوم، ٣:٠٠ م · لم تبدأ
  - مصطفى حسن / المنصور (٣): [عالية] مراجعة طلب متجر مرفوض · المنصور · كافيه الملتقى · متأخرة · أمس · متأخرة | [متوسطة] جرد ثلاجة العرض · المنصور · أسواق المنصور · اليوم، ٣:٠٠ م · قيد التنفيذ | [عادية] تسليم مواد ترويجية · المنصور · ماركت الربيع · غداً، ١٢:٠٠ م · لم تبدأ
  - علي كاظم / زيونة (٣): [عالية] زيارة عميل جديد · زيونة · سوبرماركت دجلة · اليوم، ١:٣٠ م · قيد التنفيذ | [عادية] تحديث بيانات الاتصال · زيونة · أسواق الهدى · غداً، ٩:٠٠ ص · لم تبدأ | [متوسطة] تأكيد موقع المتجر · زيونة · ماركت الزهور · غداً، ١١:٠٠ ص · لم تبدأ
  - حسين سعد / الجادرية (٢): [متوسطة] متابعة عقد التوريد · الجادرية · أسواق الياسمين · اليوم، ٤:٠٠ م · لم تبدأ | [عادية] توثيق واجهة المتجر · الجادرية · ماركت السلام · غداً، ١٠:٠٠ ص · لم تبدأ
- Cards stack top-down from the heading; button follows last card (not pinned to bottom). Column bg fills remaining height.
