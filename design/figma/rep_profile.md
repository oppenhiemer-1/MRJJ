# 04 · ملف المندوب (rep_profile) — frame 3:17

Sidebar active item: **المندوبون** (reps). Page body 3:20 = 1208x820. Screenshot: rep_profile.png.

## Page body 3:20
Column, padding T22 R28 B24 L28, gap 18. Cards: bg #2E2A2B, radius 14.

### Page heading 3:906 — 1152x60, row space-between, center
- Right: Title 3:912 (column, end):
  - "ملف المندوب" Cairo Black 28 / lh45 #FFFFFF
  - breadcrumb "المندوبون  /  أحمد علي" Cairo Regular 12 / lh19 #C9C8C8
- Left: Rep actions 3:907, row gap 12 (visual order L→R):
  - Button/Secondary "عرض على الخريطة" 130x44 (bg #3D393A, r12, SemiBold 14/23 white) → map focused on rep
  - Button/Primary "＋ إسناد مهمة" 145x44 (bg #FFF100, r12, drop shadow 3,3,0 #000, SemiBold 14/23 #111011) → opens new-task modal prefilled with rep

### Rep identity and shift 3:915 — 1152x172, card, padding 20/16, row space-between, center
Three groups (RTL: identity at right, numbers middle, shift at left):
- Rep identity 3:931 (426x116, row gap 12, end):
  - Portrait 3:937 96x110, radius 12, cover (data image; sample saved as rep_profile_portrait_sample.png)
  - Labels 3:932 column gap 2, end:
    - "أحمد علي" Black 25 / lh40 #FFFFFF
    - "مندوب مبيعات  ·  MRJ-018" Regular 12 / lh19 #C9C8C8
    - "٠٧٧٠ ١٢٣ ٤٥٦٧" Regular 12 / lh19 #FFFFFF
    - "انضم في ١٥ آذار ٢٠٢٥" Regular 10 / lh16 #C9C8C8
- Shift numbers 3:921 (300 wide, row space-between, 3 stats 92x95 each, column end):
  - value Black 27 / lh43 #FFF100; label Regular 11 / lh18 #C9C8C8
  - (right→left) "94%" نسبة الالتزام · "3" متاجر جديدة · "6 / 8" زيارات اليوم
- Today shift 3:916 (300x132, column gap 4, end):
  - "دوام اليوم  ● متصل الآن" SemiBold 13 / lh21 #2FBF71
  - "08:30 — 16:30" Black 25 / lh40 #FFF100
  - "٥ ساعات و١٢ دقيقة في الميدان" Regular 12 / lh19 #C9C8C8
  - "بغداد · الكرادة  |  ٢٣٫٤ كم" Regular 11 / lh18 #C9C8C8

### Rep performance workspace 3:938 — 1152x486, row gap 20
Left (LTR) = Today tasks 328 wide; right = Targets and visits 804 wide.

#### Targets and visits 3:956 — 804x486, column gap 18
- Monthly target progress 3:957 — 804x144 card, padding 20/16, column gap 12, end
  - Heading 3:958 (764x28, space-between): right "التقدم نحو الأهداف الشهرية" Black 17 / lh27 white; left "كانون الأول ٢٠٢٦" Regular 11 / lh18 #C9C8C8
  - Indicators 3:961 row gap 28, three 236x65 columns (gap 4), right→left:
    - label row 236x24 space-between: name (right) Regular 11 #C9C8C8, value (left) Black 14 / lh22 #FFF100
    - "Liquid target progress" bar 236x10: pill radius 5, track #FFF100 full width, fill #F6921E from left edge to pct with a wavy (liquid) right edge. Draw in code.
    - الزيارات 64 / 80 (80%) · المتاجر الجديدة 18 / 25 (72%) · المهام المكتملة 22 / 30 (73%)
- Today visits table 3:983 — 804x324 card, padding 20/16, column, end
  - Heading 3:984 (764x37, space-between, bottom-aligned): right "زيارات اليوم" Black 17 / lh27 white; left "٦ زيارات مكتملة" Regular 11 / lh18 #2FBF71
  - Header row 3:987 764x38, bg #111011 (no radius), px12, space-between; text SemiBold 11 / lh18 #FFF100
  - Columns (right→left): المتجر 300 · وقت الوصول 135 · المدة 130 · الحالة 125
  - Body rows 764x43, px12, bottom border 1 #3D393A, Regular 11 / lh18 white; status col color: "مكتملة" #2FBF71, "جارية الآن" #FFF100
  - Rows: سوبرماركت دجلة ٠٨:٤٥ ص ١٨ دقيقة مكتملة · أسواق الياسمين ٠٩:٣٠ ص ٢٤ دقيقة مكتملة · أسواق النخيل ١٠:٣٥ ص ٢١ دقيقة مكتملة · ماركت الرافدين ١١:١٠ ص ١٥ دقيقة مكتملة · بقالة البركة ١١:٤٥ ص — جارية الآن

#### Today tasks 3:939 — 328x486 card, padding 20/16, column gap 12, end
- "مهام اليوم" Black 18 / lh29 white
- "٣ مهام مفتوحة  ·  ٢ مكتملة" Regular 12 / lh19 #C9C8C8
- 3 mini task cards 288x104, bg #231F20, radius 12, padding T12 X14, column gap 6, end:
  - title SemiBold 13 / lh21 white (width 260)
  - due "◷ <time>" Regular 11 / lh18; status Regular 10 / lh16 — both in the status color
  - "تحديث صور أسواق النخيل" / "◷ اليوم، ١٢:٠٠ م" / "عالية الأولوية" → #E5484D
  - "متابعة طلب ماركت الرافدين" / "◷ اليوم، ٢:٣٠ م" / "قيد التنفيذ" → #FFF100
  - "زيارة عميل جديد في الكرادة" / "◷ اليوم، ٣:٠٠ م" / "قيد التنفيذ" → #C9C8C8
- Button/Secondary full width 288x40 "عرض جميع المهام" → tasks screen filtered by rep

## Assets
rep_profile_progress_visits_80pct.svg / _stores_72pct / _tasks_73pct (236x10, reference only — draw in code); rep_profile_portrait_sample.png (sample rep photo, data-driven).
