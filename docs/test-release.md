# تجربة التطبيق على الهواتف (أندرويد وآيفون)

تطبيق المندوب واحد مكتوب بـ Flutter ويعمل على الأندرويد والآيفون. المعرّف `iq.mrj.mobile` على المنصتين.

| الجزء | أين يعمل | الملف |
|---|---|---|
| الخادم للتجربة | هذا الحاسوب، عبر نفق Cloudflare مؤقت | `scripts/start-test-server.cmd` |
| نسخة أندرويد (APK) | GitHub Actions في السحابة | `.github/workflows/android-apk.yml` |
| نسخة الآيفون (TestFlight) | ماك الشريك | `scripts/ios-testflight.sh` |
| فحص بناء الآيفون (اختياري) | GitHub Actions على macOS | `.github/workflows/ios-check.yml` |

---

## 1. تشغيل الخادم للتجربة

الهواتف لا تصل إلى `localhost`، لذلك يفتح السكربت عنواناً عاماً مؤقتاً بـ https.

1. تأكد أن PostgreSQL يعمل على هذا الحاسوب.
2. انقر نقراً مزدوجاً على `scripts\start-test-server.cmd`.
3. سيظهر عنوان مثل `https://xxxx-xxxx.trycloudflare.com` ويُنسخ إلى الحافظة. أرسله للمختبرين.
4. أبقِ النافذة مفتوحة طوال التجربة، وأبقِ الحاسوب مستيقظاً.

**يتغيّر العنوان في كل مرة تشغّل فيها السكربت.** يدخل المختبر العنوان الجديد من زر **الخادم** أسفل شاشة الدخول في التطبيق، ولا يحتاج إعادة تثبيت.

> هذا الحل للتجربة فقط. للاستخدام الفعلي يُنشر الخادم على VPS بدومين ثابت (القسم 2 من `MRJ_PLAN.md`).

---

## 2. أندرويد: ملف APK

### البناء (على GitHub، دون أدوات أندرويد على الحاسوب)

يُبنى ملف APK تلقائياً على خوادم GitHub مع كل `push` يغيّر التطبيق. البناء مجاني ضمن 2000 دقيقة شهرياً للمستودع الخاص، ويستغرق البناء الواحد نحو 10 دقائق.

**مرة واحدة: مفتاح التوقيع.**

1. المفتاح محفوظ خارج المشروع في `C:\Users\hassa\Documents\MRJ-keys\`:
   - `mrj-release.p12`: المفتاح.
   - `mrj-release-password.txt`: كلمة سره.
2. **احتفظ بنسخة احتياطية من هذا المجلد.** إذا ضاع المفتاح فلن يقبل أندرويد تحديث التطبيق، وعلى كل مختبر حذفه وتثبيته من جديد.
3. على GitHub افتح المستودع، ثم **Settings**، ثم **Secrets and variables**، ثم **Actions**، ثم **New repository secret**، وأضف قيمتين:

   | الاسم | القيمة |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | محتوى المفتاح بصيغة base64 (الأمر الأول أدناه ينسخه) |
   | `ANDROID_KEYSTORE_PASSWORD` | كلمة السر (الأمر الثاني أدناه ينسخها) |

   انسخ القيمة الأولى إلى الحافظة، ثم الصقها في GitHub:
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\Documents\MRJ-keys\mrj-release.p12")) | Set-Clipboard
   ```
   ثم انسخ القيمة الثانية والصقها:
   ```powershell
   Get-Content "$env:USERPROFILE\Documents\MRJ-keys\mrj-release-password.txt" -Raw | Set-Clipboard
   ```

**كل نسخة جديدة:**

1. افتح تبويب **Actions** في المستودع، ثم **Android APK**.
2. كل رفع إلى `main` يغيّر التطبيق يبني نسخة بعنوان الخادم الحقيقي (`PROD_SERVER` أعلى ملف `.github/workflows/android-apk.yml`). لبناء يدوي اضغط **Run workflow**، ويمكنك كتابة عنوان خادم آخر في الحقل.
3. بعد انتهاء البناء افتح التشغيل، ونزّل **MRJ-android** من قسم Artifacts. ستحصل على ملف zip، وبداخله `MRJ-<الإصدار>-<رقم البناء>.apk`.
   أما **MRJ-android-emulator** فنسخة للمحاكي على الحاسوب فقط (x86_64)، ولا تعمل على الهواتف.

### التثبيت (على هاتف المختبر)

1. أرسل ملف APK عبر واتساب أو تيليغرام أو البريد.
2. يفتح المختبر الملف. عند أول مرة يطلب أندرويد السماح لهذا التطبيق (واتساب مثلاً) بتثبيت تطبيقات غير معروفة، فيوافق المختبر.
3. قد يظهر تحذير Play Protect لأن التطبيق ليس من المتجر. يختار المختبر **تثبيت على أي حال**.
4. للتحديث: أرسل ملف APK الجديد، وسيُثبَّت فوق القديم دون فقدان البيانات.

---

## 3. الآيفون: TestFlight من ماك الشريك

### ما يلزم مرة واحدة

**أ. حساب Apple Developer مدفوع** (99 دولاراً سنوياً) باسمك أو باسم الشريك. التفعيل يستغرق يوماً أو يومين: <https://developer.apple.com/programs/enroll/>

**ب. تجهيز الماك:**

1. ثبّت **Xcode** من Mac App Store، وافتحه مرة واحدة ووافق على الترخيص، وثبّت منصة iOS حين يطلبها.
2. ثبّت Flutter بنفس إصدار المشروع (3.50.2):
   ```bash
   git clone https://github.com/flutter/flutter.git -b 3.50.2 ~/development/flutter
   echo 'export PATH="$HOME/development/flutter/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
   flutter doctor
   ```
   إذا طلب `flutter doctor` تثبيت CocoaPods فشغّل `brew install cocoapods`.
3. انسخ المشروع من GitHub. يجب أن يكون للشريك صلاحية على المستودع الخاص (Settings ثم Collaborators):
   ```bash
   git clone https://github.com/oppenhiemer-1/MRJJ.git ~/mrj
   ```
4. في Xcode افتح **Settings** ثم **Accounts** واضغط **+** لإضافة حساب Apple المدفوع.

**ج. تسجيل التطبيق لدى Apple:**

1. افتح <https://developer.apple.com/account/resources/identifiers/list> واضغط **+**، ثم **App IDs**، ثم **App**.
   - Description: `MRJ`
   - Bundle ID: اختر **Explicit** واكتب `iq.mrj.mobile`
2. افتح <https://appstoreconnect.apple.com/apps> واضغط **+**، ثم **New App**.
   - Platform: **iOS**
   - Name: `MRJ`، أو `MRJ Rep` إن كان الاسم محجوزاً.
   - Primary Language: **Arabic**
   - Bundle ID: `iq.mrj.mobile`
   - SKU: `mrj-mobile`

**د. التوقيع (مرة واحدة):**

1. على الماك شغّل:
   ```bash
   open ~/mrj/app/ios/Runner.xcworkspace
   ```
2. اختر **Runner** من القائمة اليسرى، ثم تبويب **Signing & Capabilities**.
3. فعّل **Automatically manage signing**، واختر الفريق (Team) من حساب Apple.
4. احفظ التغيير وارفعه:
   ```bash
   git commit -am "iOS signing team" && git push
   ```
   بعدها لن يحتاج أحد تكرار هذه الخطوة.

### كل نسخة جديدة

```bash
cd ~/mrj && git pull
scripts/ios-testflight.sh
```

1. السكربت يشغّل الاختبارات ثم يبني النسخة، ويفتح Xcode Organizer تلقائياً.
2. في Organizer اضغط **Distribute App**، ثم **App Store Connect**، ثم **Distribute**.
3. بعد 10 إلى 30 دقيقة تظهر النسخة في App Store Connect تحت تبويب **TestFlight**.

### إضافة المختبرين

- **داخلي** (حتى 100 شخص، بلا مراجعة):
  1. افتح TestFlight، ثم **Internal Testing**، ثم **+**.
  2. أضف أشخاصاً مسجلين في **Users and Access**.
- **خارجي** (حتى 10,000 شخص):
  1. افتح **External Testing** وأنشئ مجموعة.
  2. أول نسخة تمر بمراجعة Apple للتجارب، وتستغرق عادة يوماً تقريباً.
- يثبّت المختبر تطبيق **TestFlight** من App Store، ويقبل الدعوة، ثم يثبّت MRJ.

---

## 4. ما يفعله المختبر عند أول فتح

1. يضغط زر **الخادم** أسفل شاشة الدخول، ويلصق العنوان الذي أرسلته له، ثم **حفظ**.
2. يدخل باسم مستخدم مندوب (مثل `rep01`) وكلمة المرور التي تعطيها له.
3. يسمح للتطبيق بالموقع والكاميرا عندما يطلبهما.

## أخطاء شائعة

| المشكلة | الحل |
|---|---|
| الدخول يفشل بخطأ اتصال | السكربت متوقف أو العنوان تغيّر. شغّل `start-test-server.cmd` وأرسل العنوان الجديد |
| أندرويد يرفض التحديث: «التطبيق غير مثبّت» | ملف APK موقّع بمفتاح آخر. ابنِ دائماً من GitHub Actions بالمفتاح نفسه |
| بناء أندرويد على GitHub يفشل في خطوة **Release signing key** | السرّان `ANDROID_KEYSTORE_*` غير مضافين |
| Xcode: `No profiles for 'iq.mrj.mobile'` | لم يُختر الفريق، أو المعرّف غير مسجّل. راجع الخطوتين ج ود |
| رفض الرفع لأن رقم البناء مكرر | اسحب آخر نسخة (`git pull`). رقم البناء هو عدد الـ commits |

## فحص بناء الآيفون قبل الماك (اختياري)

1. افتح **Actions**، ثم **iOS build check**، ثم **Run workflow**.
2. الفحص يبني نسخة آيفون غير موقّعة على macOS ليتأكد أن الكود يُبنى قبل أن يصل إلى الماك.
3. ملاحظة على الكلفة: دقائق macOS تُحسب عشرة أضعاف من الرصيد المجاني، لذلك شغّله عند الحاجة فقط.
