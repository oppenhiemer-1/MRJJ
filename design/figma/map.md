# 03 · الخريطة المباشرة (map) — frame 3:12

Sidebar active item: **الخريطة** (map). Page body node 3:15 = 1208x820 at (0,80) of workspace.
Screenshot: map.png. Fonts: Cairo. All text right-aligned (RTL).

## Page body 3:15
Column, padding T22 R28 B24 L28, gap 18, bg = page bg (#231F20 inherited).

### Page heading 3:759 — 1152x60, row, space-between, center-aligned
- Right: Title 3:762 (column, end-aligned)
  - 3:763 "الخريطة المباشرة" Cairo Black 28 / lh45, #FFFFFF
  - 3:764 "فريقك في الميدان، في مكان واحد" Cairo Regular 12 / lh19, #C9C8C8
- Left: Live status 3:761 "آخر تحديث قبل ١٢ ثانية  ●" Cairo SemiBold 12 / lh19, #2FBF71 (dot glyph is the live indicator, rendered leftmost)

### Live field operations 3:765 — 1152x690, row, gap 16
Left (in LTR coords) = map card 810 wide; right = rep list 326 wide.

#### Map card 3:766 — 810x690, bg #282526, radius 14, clip
- Base map 3:767 (810x690) = asset `map_streets_tigris_route.svg`: bg #282526, street grid strokes #393536 (w8/9, diagonal), main roads #494546 w17 & #302C2D w11, Tigris river #171D1D w65 with #3D4745 w2 edge, daily route polyline #111011 w10 under #FFF100 w4 (route through stops 1→6).
- District labels (Cairo SemiBold 17 / lh27, #817B7D): "المنصور" (right edge x136,y155), "الكرادة" (x400,y490), "زيونة" (x676,y250), "الجادرية" (x425,y610). River label "نهر دجلة" same style, color #8A9992 (x599,y370). x = right edge.
- Store pins 28x36 (teardrop, fill #111011, 2px white stroke, inner dot r5 at (14,14)): dot color by store size — large #FFF100, medium #F6921E, small #FFFFFF. Positions (left,top): 0 (100,275) Y; 1 (230,160) W; 2 (340,90) O; 3 (670,440) Y; 4 (710,160) W; 5 (590,550) O; 6 (290,560) W; 7 (70,570) O; 8 (400,395) Y; 9 (680,610) W; 10 (635,110) Y. Anchor = bottom tip (14,34).
- Visit stops 1..6: 25x25 circle bg #FFF100, radius 13; number Cairo Black 11 / lh18, #000000 centered. Positions: 1 (108,468), 2 (176,438), 3 (228,353), 4 (298,366), 5 (330,278), 6 (406,253).
- Live reps 44x44: circle r20 fill #111011, stroke 3; arrow (navigation) glyph; status dot r5 at top-right (36,7) #2FBF71 with 2px #231F20 stroke. Selected rep: stroke+arrow #FFF100 (`map_live_rep_selected.svg`) at (438,170) أحمد علي; others white (`map_live_rep.svg`) at (170,225) مصطفى حسن, (660,370) علي كاظم.
- Selected rep callout 3:853 — 180x66 at (480,170), bg #2E2A2B, radius 10, padding R12 T7, column end-aligned:
  - "أحمد علي  ●" Cairo SemiBold 13 / lh21, #FFFFFF
  - "يتحرك الآن · ٢٨ كم/س" Cairo Regular 10 / lh16, #2FBF71
- Map filters 3:856 — 478x40 at (310,18), bg #2E2A2B, radius 10, centered text: "● المندوبون    |    ● المتاجر    |    مسار اليوم ☑" Cairo SemiBold 12 / lh19, #FFFFFF. Three toggles: reps layer, stores layer, today's route (checkbox).
- Map controls 3:858 — 38x122 at (18,20), bg #2E2A2B, radius 10, column gap 4, center: "＋", "−", "⌖" Cairo Regular 22 / lh35 white (zoom in, zoom out, recenter).
- Map key 3:862 — 450x38 at (340,634), bg #2E2A2B, radius 10, row gap 12 centered, Cairo Regular 11 / lh18: "● كبير" #FFF100, "● متوسط" #F6921E, "● صغير" #FFFFFF, "━━ مسار المندوب" #FFF100.
- Scale caption 3:867 (left 18, top 658, right edge x158): "خريطة تخطيطية · بغداد  |  500 m ━━━" Cairo Regular 10 / lh16, #C9C8C8.

#### Live rep list 3:868 — 326x690, bg #2E2A2B, radius 14, padding 18/16, column gap 8, end-aligned
- 3:869 "المندوبون في الميدان" Cairo Black 18 / lh29, #FFFFFF
- 3:870 "١٨ نشط  /  ٤ غير متصل" Cairo Regular 12 / lh19, #2FBF71
- Search 3:871 (shared Input / Search) 294x42, bg #3D393A, radius 12, px16, gap 8; placeholder "ابحث عن مندوب" SemiBold 13 #C9C8C8 + search icon 20.
- Rep rows (5) 294x82, radius 10, padding T8 X12, column gap 1, end-aligned. Selected row bg #3D393A; others #2E2A2B (same as panel).
  - Line 1 (270x25, row space-between, end): status (left) Cairo Regular 10 / lh16 #2FBF71 (offline-ish: #C9C8C8); name (right) Cairo SemiBold 14 / lh22 #FFFFFF.
  - Line 2: "<district>  ·  n / m زيارات" Cairo Regular 11 / lh18, #C9C8C8.
  - Selected only, line 3: "عرض ملف المندوب ←" Cairo Regular 10 / lh16, #FFF100 (link → rep profile).
  - Data: أحمد علي / ● متصل الآن / الكرادة · ٦ / ٨ زيارات (selected); مصطفى حسن / ● منذ دقيقة / المنصور · ٥ / ٨; علي كاظم / ● منذ دقيقتين / زيونة · ٧ / ٩; حسين سعد / ● منذ ٣ دقائق / الجادرية · ٤ / ٧; محمد حيدر / ● منذ ١٨ دقيقة (#C9C8C8) / بغداد الجديدة · ٣ / ٨.
- Daily route summary 3:902 — 294x88 at bottom, bg #231F20, radius 10, padding R12 T10, column gap 3:
  - "مسار أحمد اليوم" SemiBold 13 / lh21 #FFFFFF
  - "٦ زيارات مكتملة  ·  ٢٣٫٤ كم" Regular 12 / lh19 #FFF100
  - "بداية الدوام ٠٨:٣٠ ص" Regular 10 / lh16 #C9C8C8

## Interactions
Map filter toggles (3), zoom +/−/recenter, rep pin tap → select & show callout, rep row tap → select rep on map, "عرض ملف المندوب ←" → rep_profile, rep search filters list.

## Assets (app/assets/figma)
map_streets_tigris_route.svg (810x690 static schematic base map, includes route line), map_store_pin_large_yellow.svg, map_store_pin_medium_orange.svg, map_store_pin_small_white.svg (28x36), map_live_rep_selected.svg, map_live_rep.svg (44x44).
