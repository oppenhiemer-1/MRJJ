# إصدار تطبيق الآيفون على TestFlight

يُبنى التطبيق على أجهزة Mac لدى Codemagic، لأن بناء تطبيقات iOS غير ممكن على ويندوز. الإعدادات كلها في ملف `codemagic.yaml` في جذر المشروع، وفيه مساران:

| المسار | ماذا يفعل | ماذا يحتاج |
|---|---|---|
| `ios-check` | يحلّل الكود ويشغّل الاختبارات ويبني نسخة iOS غير موقّعة، مع كل `push` | حساب Codemagic فقط |
| `ios-testflight` | يبني نسخة موقّعة ويرفعها إلى TestFlight، ويُشغَّل يدوياً | كل الخطوات أدناه |

ثوابت المشروع:
- معرّف التطبيق (Bundle ID): `iq.mrj.mobile`
- الأجهزة: آيفون فقط، بالوضع العمودي.
- مفتاح شهادة التوقيع: `C:\Users\hassa\Documents\MRJ-keys\ios_distribution_private_key`. احتفظ به ولا تضعه في git ولا ترسله لأحد.

## ما يلزم قبل البدء

1. **حساب Apple Developer مدفوع**: 99 دولاراً في السنة.
2. **حساب GitHub** يُرفع إليه المشروع في مستودع خاص.
3. **حساب Codemagic**: مجاني للحسابات الشخصية، ويشمل 500 دقيقة بناء على Mac كل شهر. البناء الواحد يستغرق نحو 20 إلى 30 دقيقة.
4. **الخادم منشور على الإنترنت بعنوان `https://`**: الآيفون لا يصل إلى `localhost` على حاسوبك. خطة النشر في القسم 2 من `MRJ_PLAN.md` (Docker Compose وCaddy لشهادة HTTPS).

## 1. الاشتراك في Apple Developer Program

1. افتح <https://developer.apple.com/programs/enroll/> وسجّل الدخول بحساب Apple ID.
2. اختر نوع الاشتراك:
   - **فرد**: أسرع.
   - **شركة**: يتطلب رقم D-U-N-S، ويظهر اسم الشركة على المتجر.
3. ادفع الرسوم. التفعيل يستغرق عادة من يوم إلى يومين.

## 2. تسجيل معرّف التطبيق

1. افتح <https://developer.apple.com/account/resources/identifiers/list>.
2. اضغط زر **+**، ثم اختر **App IDs**، ثم **App**.
3. املأ الحقول:
   - Description: `MRJ`
   - Bundle ID: اختر **Explicit** واكتب `iq.mrj.mobile`
4. لا تفعّل أي Capabilities إضافية، ثم اضغط **Continue** ثم **Register**.

## 3. إنشاء التطبيق في App Store Connect

1. افتح <https://appstoreconnect.apple.com/apps>.
2. اضغط **+**، ثم **New App**.
3. املأ الحقول:
   - Platforms: **iOS**
   - Name: `MRJ`. إذا كان الاسم محجوزاً فاكتب `MRJ Rep`.
   - Primary Language: **Arabic**
   - Bundle ID: `iq.mrj.mobile`
   - SKU: `mrj-mobile`
   - User Access: **Full Access**

## 4. مفتاح App Store Connect API

1. افتح App Store Connect، ثم **Users and Access**، ثم **Integrations**، ثم **App Store Connect API**، ثم **Team Keys**.
2. في المرة الأولى اضغط **Request Access** ووافق على الشروط.
3. اضغط **Generate API Key**:
   - Name: `Codemagic`
   - Access: **App Manager**
4. نزّل ملف `.p8`. يمكن تنزيله مرة واحدة فقط، فاحفظه في مكان آمن خارج المشروع، مثلاً `Documents\MRJ-keys`.
5. انسخ **Issuer ID** الظاهر أعلى الصفحة، و**Key ID** الظاهر بجانب المفتاح.

## 5. ربط Codemagic

1. افتح <https://codemagic.io/signup> وسجّل الدخول بحساب GitHub.
2. اضغط **Add application**، واختر GitHub، ثم مستودع MRJ.
3. اختر نوع المشروع **Flutter App**، ثم اختر الإعداد من **codemagic.yaml**.
4. أضف مفتاح Apple:
   - افتح **Team settings** (أو Personal Account)، ثم **Integrations**، ثم **Developer Portal**، ثم **Connect**.
   - **اسم المفتاح** يجب أن يكون حرفياً `MRJ App Store Connect`.
   - Issuer ID وKey ID: من الخطوة 4.
   - ارفع ملف `.p8`.
5. أضف المتغيرات: من صفحة التطبيق في Codemagic افتح **Environment variables**، وأضف متغيرين في مجموعة اسمها `mrj_ios`:

   | الاسم | القيمة | Secret |
   |---|---|---|
   | `API_BASE` | عنوان الخادم بدون `/api/v1`، مثل `https://api.example.com` | لا |
   | `CERTIFICATE_PRIVATE_KEY` | محتوى ملف `ios_distribution_private_key` كاملاً، بما فيه سطرا BEGIN وEND | **نعم** |

   لنسخ المفتاح إلى الحافظة دون إظهاره على الشاشة:
   ```powershell
   Get-Content "$env:USERPROFILE\Documents\MRJ-keys\ios_distribution_private_key" -Raw | Set-Clipboard
   ```

## 6. البناء والرفع

1. في Codemagic اضغط **Start new build**، واختر المسار **iOS → TestFlight** والفرع `main`.
2. في التشغيل الأول ينشئ Codemagic شهادة التوزيع وملف Provisioning Profile تلقائياً، ويعيد استخدامهما في المرات التالية.
3. بعد نجاح البناء تعالج Apple النسخة خلال 10 إلى 30 دقيقة، ثم تظهر في تبويب **TestFlight**.
4. رقم البناء يزيد تلقائياً مع كل تشغيل (`PROJECT_BUILD_NUMBER`). رقم الإصدار يُؤخذ من `version` في `app/pubspec.yaml`.

## 7. إضافة المختبرين

- **الاختبار الداخلي** (حتى 100 شخص، بلا مراجعة من Apple):
  1. افتح TestFlight، ثم **Internal Testing**، ثم **+**، وأنشئ مجموعة.
  2. أضف أشخاصاً مسجلين مسبقاً في Users and Access.
- **الاختبار الخارجي** (حتى 10,000 شخص):
  1. افتح **External Testing** وأنشئ مجموعة.
  2. أول نسخة تمر بمراجعة Apple للتجارب، وتستغرق عادة يوماً تقريباً.
  3. أرسل رابطاً عاماً أو دعوات بالبريد.
- المختبر يثبّت تطبيق **TestFlight** من App Store، ثم يقبل الدعوة، ثم يثبّت MRJ.

## أخطاء شائعة

| الرسالة | السبب | الحل |
|---|---|---|
| `API_BASE` أو `CERTIFICATE_PRIVATE_KEY` غير موجود | المجموعة `mrj_ios` ناقصة | الخطوة 5 |
| `No bundle ID found` أو ما يشبهها | المعرّف غير مسجّل | الخطوة 2 |
| `maximum number of certificates` | Apple تسمح بعدد محدود من شهادات التوزيع | ألغِ شهادة قديمة من Certificates ثم أعد التشغيل |
| فشل الرفع: `app record` غير موجود | التطبيق غير منشأ في App Store Connect | الخطوة 3 |
| التطبيق يفتح لكن الدخول يفشل | `API_BASE` خاطئ، أو الخادم غير متاح عبر https | افتح `API_BASE/health` من متصفح الآيفون |

إذا ضاع ملف المفتاح:
1. ألغِ شهادة **Apple Distribution** من موقع المطورين.
2. أنشئ مفتاحاً جديداً:
   ```powershell
   ssh-keygen -t rsa -b 2048 -m PEM -f "$env:USERPROFILE\Documents\MRJ-keys\ios_distribution_private_key" -q -N '""'
   ```
3. حدّث قيمة `CERTIFICATE_PRIVATE_KEY` في Codemagic.
