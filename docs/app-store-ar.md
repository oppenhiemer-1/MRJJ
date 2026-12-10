# رفع تطبيق MRJ للآيفون إلى آبل

هذا الدليل يشرح كيف يصل تطبيق المندوب إلى آيفون المندوبين: من إنشاء حساب المطوّر، إلى أول نسخة في TestFlight، ثم النشر.

**لا تحتاج جهاز Mac.** نسخة آيفون تُبنى وتُوقَّع وتُرفع على جهاز Mac من GitHub، عبر سير العمل `.github/workflows/ios-release.yml`.

- **معرّف التطبيق (Bundle ID):** `iq.mrj.mobile`
- **عنوان الخادم المكتوب داخل النسخة:** `https://164-90-163-39.sslip.io`. لو اشتريتم نطاقاً لاحقاً، يلزم رفع نسخة جديدة.

---

## ١. خطوات الغد بالترتيب

### الخطوة ١: حساب Apple Developer (عليك)

1. ادخل إلى developer.apple.com/programs/enroll بحساب Apple ID.
2. اختر نوع الحساب:
   - **فرد (Individual):**
     - يُفعَّل عادة خلال يوم أو يومين.
     - يظهر اسمك الشخصي بائعاً في المتجر.
   - **منظمة (Organization):**
     - يحتاج رقم D-U-N-S للشركة، ويأخذ أسبوعاً أو أكثر.
     - يظهر اسم الشركة بائعاً في المتجر.
     - يمكن نقل التطبيق من حساب فرد إلى حساب منظمة لاحقاً.
3. الرسوم ٩٩ دولاراً سنوياً. تدفعها أنت، ولا يدخلها أحد نيابة عنك.

### الخطوة ٢: تسجيل معرّف التطبيق (عليك، دقيقتان)

1. افتح developer.apple.com/account، ثم Certificates, Identifiers & Profiles، ثم Identifiers.
2. اضغط **+** واختر App IDs، ثم App.
3. اكتب Description: `MRJ`.
4. اختر Bundle ID: Explicit، واكتب `iq.mrj.mobile`.
5. لا تفعّل أي Capability إضافية، ثم اضغط Register.

### الخطوة ٣: إنشاء التطبيق في App Store Connect (عليك)

1. افتح appstoreconnect.apple.com، ثم Apps، ثم **+**، ثم New App.
2. املأ الحقول:
   - Platforms: iOS
   - Name: اسم المتجر (انظر القسم ٢؛ إن كان `MRJ` محجوزاً جرّب البدائل)
   - Primary Language: Arabic
   - Bundle ID: `iq.mrj.mobile`
   - SKU: `mrj-ios`
   - User Access: Full Access

### الخطوة ٤: مفتاح الرفع الآلي (عليك)

1. في App Store Connect افتح Users and Access، ثم Integrations، ثم App Store Connect API، ثم Team Keys، واضغط **+**.
2. Name: `GitHub upload`، وAccess: **Admin**.
   - صلاحية Admin لازمة حتى ينشئ Xcode شهادة التوزيع بنفسه.
3. نزّل ملف `.p8`. **يُنزَّل مرة واحدة فقط، فاحفظه في مكان آمن.**
4. انسخ **Key ID** و**Issuer ID** الظاهرين في الصفحة.
5. خذ **Team ID** (عشرة أحرف) من developer.apple.com/account، قسم Membership details.

### الخطوة ٥: وضع المفاتيح في GitHub (عليك، لا أُدخلها أنا)

1. افتح github.com/oppenhiemer-1/MRJJ، ثم Settings، ثم Secrets and variables، ثم Actions، ثم New repository secret.
2. أضف أربعة أسرار بهذه الأسماء بالضبط:

| الاسم | القيمة |
|---|---|
| `APPLE_TEAM_ID` | Team ID |
| `ASC_KEY_ID` | Key ID |
| `ASC_ISSUER_ID` | Issuer ID |
| `ASC_KEY_P8` | افتح ملف `.p8` بالمفكرة وانسخ نصه كاملاً، مع السطرين `BEGIN` و`END` |

### الخطوة ٦: البناء والرفع (عليّ)

1. أرفع وسماً (tag) مثل `ios-v1.0.0`، فيبدأ سير العمل «iOS release (TestFlight)».
2. بعد نحو ٣٠–٤٠ دقيقة تظهر النسخة في App Store Connect، في تبويب TestFlight.
3. تبقى النسخة بحالة Processing بين ٥ و٣٠ دقيقة.
4. سؤال التشفير (Export Compliance) مُجاب داخل التطبيق: `ITSAppUsesNonExemptEncryption = NO`، لأن التطبيق يستخدم HTTPS العادي فقط.

### الخطوة ٧: تجربة TestFlight

- **مجموعة داخلية (Internal Testing):**
  - حتى ١٠٠ شخص، ويجب أن يكونوا مضافين في Users and Access.
  - لا تحتاج مراجعة من آبل، فتصلهم النسخة فوراً.
  - مناسبة لك وللمشرف ولمندوب أو اثنين للتجربة.
- **مجموعة خارجية (External Testing):**
  - حتى ١٠ آلاف شخص، برابط عام (Public Link) يفتحه المندوب في تطبيق TestFlight.
  - أول نسخة تحتاج مراجعة تجريبية (Beta App Review)، وتأخذ عادة يوماً.
- **ملاحظة:** كل نسخة TestFlight تنتهي بعد **٩٠ يوماً**، فيلزم رفع نسخة جديدة قبلها.

### الخطوة ٨: تجربة الميدان قبل النشر

جرّب على آيفون حقيقي:

1. ابدأ وردية، ثم اقفل الشاشة وامشِ ١٠ دقائق، وتأكد أن المسار ظهر في تطبيق ويندوز.
2. أضف متجراً بصورة من الكاميرا.
3. سجّل وصولاً ومغادرة لزيارة.
4. أطفئ الإنترنت، واعمل قليلاً، ثم أعده وتأكد أن المزامنة تمت.
5. جرّب قفل التطبيق بـ Face ID عند العودة إليه.

---

## ٢. معلومات صفحة المتجر

| الحقل | القيمة المقترحة |
|---|---|
| الاسم (Name) | `MRJ` (بدائل إن كان محجوزاً: `MRJ Field`، `MR Juice Field`، `مستر جوس الميدان`) |
| العنوان الفرعي (Subtitle) | `تطبيق مندوبي المبيعات الميداني` |
| الفئة (Category) | Business |
| السعر | مجاني |
| التصنيف العمري | 4+ (أجب «لا» على كل أسئلة المحتوى) |
| رابط الخصوصية (Privacy Policy URL) | `https://164-90-163-39.sslip.io/privacy` |
| رابط الدعم (Support URL) | يحتاج صفحة فيها رقم أو بريد للتواصل. أعطني بيانات التواصل وأضيف صفحة `/support` على الخادم |
| حقوق النشر (Copyright) | `© 2026 MR Juice` |

### الوصف (Description) بالعربية

```
MRJ هو التطبيق الميداني لمندوبي مبيعات مستر جوس.

• تسجيل المتاجر الجديدة بموقعها الدقيق وصورة الواجهة وبيانات المسؤول.
• تسجيل الزيارات: الوصول والمغادرة، ومستوى تعاون المتجر، وتقرير الزيارة وصور الرفوف.
• خريطة المتاجر وقائمة بها مع البحث والفلاتر.
• مهام وأهداف يومية وأسبوعية وشهرية يحددها المشرف.
• يعمل دون إنترنت، ويزامن البيانات تلقائياً عند عودة الاتصال.
• تتبع الموقع أثناء الوردية فقط، بعد موافقة المندوب، ليرى المشرف مسار اليوم.

التطبيق مخصص لموظفي الشركة. الحسابات ينشئها مدير النظام.
```

### الوصف بالإنجليزية (إن أضفتم لغة English)

```
MRJ is the field app for MR Juice sales representatives.

• Register new stores with their exact location, storefront photo and contact.
• Log visits: check-in and check-out, store cooperation, visit report and shelf photos.
• Store map and list with search and filters.
• Daily, weekly and monthly tasks and targets set by the supervisor.
• Works offline and syncs automatically when the connection returns.
• Location is recorded only during a shift, with the rep's consent, so the supervisor sees the day's route.

For company employees only. Accounts are created by the system administrator.
```

**الكلمات المفتاحية (Keywords):** `مندوب,مبيعات,متاجر,زيارات,ميداني,MRJ,field,sales,stores,visits`

### صور الشاشة

- آبل تطلب صوراً لشاشة **6.9 إنش** (1320×2868 أو 1290×2796)، من ٣ إلى ١٠ صور.
- مصدرها جولة محاكي آيفون (سير العمل `ios-simulator.yml`، وملف `iphone-screens`)، لأنها تعمل على iPhone Pro Max.
- الأنسب للمتجر:
  - الرئيسية والوردية نشطة.
  - قائمة المتاجر.
  - صفحة متجر.
  - شاشة الزيارة.
  - الخريطة.
  - المهام.

---

## ٣. خصوصية التطبيق (App Privacy)

افتح App Store Connect، ثم التطبيق، ثم App Privacy، ثم Get Started.

- **Do you or your third-party partners collect data from this app?** Yes
- **التتبع (Tracking):** **No** لكل نوع. التطبيق لا يربط البيانات بتطبيقات أو مواقع شركات أخرى للإعلانات.

| نوع البيانات | الغرض | مرتبطة بهوية المستخدم؟ |
|---|---|---|
| Location → Precise Location | App Functionality | Yes |
| Contact Info → Name | App Functionality | Yes |
| Contact Info → Phone Number | App Functionality | Yes |
| User Content → Photos or Videos | App Functionality | Yes |
| User Content → Other User Content (تقارير الزيارات) | App Functionality | Yes |
| Identifiers → User ID | App Functionality | Yes |

لا يجمع التطبيق بيانات تشخيص (Diagnostics)، ولا بيانات استخدام (Usage Data)، ولا معرّف إعلانات.

---

## ٤. معلومات المراجعة (App Review Information)

**حساب تجريبي للمراجعين:**

1. أنشئ من تطبيق ويندوز مندوباً باسم مستخدم مثل `apple.review`.
2. أسند إليه منطقة واحدة.
3. اكتب اسم المستخدم وكلمة المرور **في App Store Connect فقط**، لا في أي ملف.
4. بعد الموافقة على التطبيق، عطّل الحساب أو غيّر كلمة مروره.

**الملاحظات (Notes)، بالإنجليزية لأن المراجعين يقرؤونها:**

```
MRJ is the field app of MR Juice's sales representatives in Iraq. Accounts are created by the
company's administrator; there is no public sign-up, so the app has no account creation and no
account deletion (the administrator deactivates accounts). A demo representative account is
provided above.

Suggested path: Home → "Start shift" (an in-app screen explains the location use before the
system permission prompt) → Stores → "+" to add a store at your current location (a storefront
photo is required) → open the store → "Check-in" (allowed within 100 m of the store's pin, so
please check in at the store you just added) → choose a cooperation level → "Check-out".
Tasks and Sync are in the bottom bar. The interface is Arabic; "English" is on the sign-in screen.

Background location: used only between "Start shift" and "End shift", which the representative
starts and ends, so the supervisor can see the day's route; the shift also ends by itself at
23:59. iOS shows the location indicator while it runs. No location is collected outside a shift.
The app works offline and syncs when the connection returns.
```

---

## ٥. طريقة التوزيع على المندوبين

1. **الآن، TestFlight:** أسرع طريقة لإيصال التطبيق إلى المندوبين. عيبها انتهاء كل نسخة بعد ٩٠ يوماً.
2. **بعدها، النشر في المتجر بتوزيع غير مدرج (Unlisted App Distribution):**
   - قدّم التطبيق للمراجعة العادية.
   - اطلب من آبل جعله «غير مدرج» عبر نموذج Unlisted App Distribution في موقع المطورين.
   - هذا النوع مخصص للتطبيقات الموجهة لجمهور محدد، مثل موظفي شركة.
   - النتيجة: لا يظهر التطبيق في البحث، ويُثبَّت برابط مباشر نرسله للمندوبين، ولا تنتهي صلاحيته.
   - النشر العام المدرج قد تعترض عليه آبل، لأن التطبيق لا يفيد إلا موظفي شركة واحدة.
3. **بعد النشر:**
   - ضع رابط المتجر في تطبيق ويندوز: الإعدادات، ثم إصدارات التطبيق، ثم iOS، ثم رابط التنزيل.
   - هكذا يظهر للمندوب زر التحديث عند صدور نسخة أحدث.

---

## ٦. رفع نسخة جديدة لاحقاً

1. ادمج التعديلات في `main`.
2. أرفع وسماً جديداً، مثل `ios-v1.0.1`، من أي جهاز عليه git:
   ```
   git tag ios-v1.0.1
   git push origin ios-v1.0.1
   ```
3. رقم البناء يزيد تلقائياً، لأنه عدد الـ commits.
4. الإصدار الظاهر للمستخدم (1.0.0) يُغيَّر من سطر `version:` في `app/pubspec.yaml`.
