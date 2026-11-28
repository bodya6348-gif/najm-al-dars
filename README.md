# نجم الدرس (Najm Al Dars)

تطبيق تعليمي لنظام Android مبني بـ **Flutter** و **Firebase** (المصادقة + Cloud Firestore)، بواجهة عربية كاملة واتجاه RTL.

---

## المحتويات

1. [ما الذي يفعله التطبيق](#1-ما-الذي-يفعله-التطبيق)
2. [المتطلبات](#2-المتطلبات)
3. [إعداد Firebase (مرة واحدة)](#3-إعداد-firebase-مرة-واحدة)
4. [إنشاء أول حساب Owner](#4-إنشاء-أول-حساب-owner)
5. [استخراج ملف APK](#5-استخراج-ملف-apk)
6. [التشغيل أثناء التطوير](#6-التشغيل-أثناء-التطوير)
7. [هيكل المشروع وطريقة التعديل](#7-هيكل-المشروع-وطريقة-التعديل)
8. [قاعدة البيانات والحماية](#8-قاعدة-البيانات-والحماية)
9. [ملاحظات مهمة](#9-ملاحظات-مهمة)

---

## 1. ما الذي يفعله التطبيق

**الشاشة الرئيسية:** اختيار "حساب طالب" أو "حساب Owner".

**الطالب**
- إنشاء حساب (الاسم الكامل، اسم المستخدم، كلمة المرور، تأكيدها) مع منع الحقول الفارغة ومنع تكرار اسم المستخدم والتأكد من تطابق كلمتي المرور.
- تسجيل الدخول، والدخول التلقائي عند فتح التطبيق مرة أخرى، وتسجيل الخروج.
- **الرئيسية:** ترحيب باسم الطالب، نسبة الإنجاز، الدروس التالية.
- **الدروس:** كل الدروس مع تصفية حسب القسم (المادة/الصف)، وصفحة الدرس فيها زر "تعليم كمكتمل".
- **حسابي:** البيانات، تاريخ التسجيل، آخر دخول، التقدم العام والتقدم في كل قسم.
- **الإعدادات:** الوضع الليلي/النهاري، تعديل الاسم الكامل، تغيير كلمة المرور، تسجيل الخروج.

**الـ Owner (المسؤول)**
- دخول منفصل، ويُرفض أي حساب ليست له صلاحية مسؤول.
- **لوحة التحكم:** أعداد الطلاب والدروس والأقسام والمسؤولين، وأحدث الطلاب.
- **الطلاب:** قائمة مع بحث بالاسم أو اسم المستخدم، ونسبة إنجاز كل طالب، وصفحة لكل طالب فيها الدروس المكتملة وغير المكتملة.
- **المحتوى:** إضافة الأقسام وتعديلها وحذفها، وإضافة الدروس (عنوان + نص + قسم) وتعديلها وحذفها.
- **المسؤولون:** إضافة مسؤول جديد، وسحب الصلاحية من مسؤول آخر.
- تغيير كلمة المرور، والوضع الليلي، وتسجيل الخروج.

> أسماء المستخدمين: أحرف إنجليزية صغيرة وأرقام و `_`، تبدأ بحرف، من 3 إلى 20 حرفًا (يتطلب ذلك نظامُ Firebase Auth).

---

## 2. المتطلبات

| الأداة | الإصدار |
|---|---|
| Flutter | قناة stable، إصدار **3.44 أو أحدث** |
| Android Studio (أو Android SDK + أدوات سطر الأوامر) | أحدث إصدار |
| JDK | 17 |
| حساب Google | لإنشاء مشروع Firebase (الخطة المجانية Spark تكفي) |

تحقق من جاهزية جهازك بالأمر: `flutter doctor`

> إذا لم ترغب في تثبيت أي شيء، يمكنك بناء الـ APK على GitHub مجانًا (راجع [الخيار أ](#الخيار-أ-البناء-التلقائي-على-github-بدون-تثبيت-أي-شيء)).

---

## 3. إعداد Firebase (مرة واحدة)

### 3.1 إنشاء المشروع
1. افتح <https://console.firebase.google.com> ثم **Add project** (إضافة مشروع)، واختر أي اسم، مثل `najm-al-dars`.
2. يمكنك تعطيل Google Analytics، فالتطبيق لا يستخدمه.

### 3.2 تفعيل تسجيل الدخول
**Build > Authentication > Get started > Sign-in method > Email/Password > Enable > Save**

> التطبيق يحوّل اسم المستخدم داخليًا إلى بريد بالشكل `username@users.najm-aldars.app`. الطالب لا يرى هذا البريد ولا يحتاج بريدًا حقيقيًا.

### 3.3 إنشاء قاعدة البيانات
1. **Build > Firestore Database > Create database**
2. اختر موقعًا قريبًا (مثل `europe-west`)، ثم **Start in production mode**.
3. افتح تبويب **Rules**، واحذف كل ما فيه، والصق محتوى الملف [`firestore.rules`](firestore.rules) كاملًا، ثم اضغط **Publish**.

### 3.4 إضافة تطبيق Android
1. من **Project settings** (أيقونة الترس) ثم **Your apps**، اضغط أيقونة **Android**.
2. اكتب في **Android package name** القيمة التالية تمامًا:
   ```
   com.najmaldars.najm_al_dars
   ```
3. اضغط **Register app**، ثم نزّل الملف **`google-services.json`**، وتجاوز باقي الخطوات بالضغط على Next.

### 3.5 إنشاء ملف الإعدادات `firebase_config.json`
ضع `google-services.json` في مجلد المشروع، ثم شغّل:
```bash
dart run tool/google_services_to_config.dart
```
سيُنشأ الملف `firebase_config.json`. **لا ترفع هذا الملف ولا `google-services.json` إلى GitHub**، فكلاهما موجود في `.gitignore`.

<details>
<summary>بديل يدوي: إنشاء الملف بنفسك</summary>

انسخ `firebase_config.example.json` باسم `firebase_config.json`، واملأ القيم من `google-services.json`:

| المفتاح | مكانه في google-services.json |
|---|---|
| `FIREBASE_API_KEY` | `client[0].api_key[0].current_key` |
| `FIREBASE_APP_ID` | `client[0].client_info.mobilesdk_app_id` |
| `FIREBASE_MESSAGING_SENDER_ID` | `project_info.project_number` |
| `FIREBASE_PROJECT_ID` | `project_info.project_id` |
| `FIREBASE_STORAGE_BUCKET` | `project_info.storage_bucket` |
</details>

---

## 4. إنشاء أول حساب Owner

لأسباب أمنية، **لا يمكن إنشاء حساب مسؤول من داخل التطبيق إلا بواسطة مسؤول موجود**. لذلك يُنشأ المسؤول الأول يدويًا مرة واحدة:

1. **Authentication > Users > Add user**
   - **Email:** اسم المستخدم الذي تريده متبوعًا بالنطاق، مثل:
     `admin@users.najm-aldars.app` (اسم المستخدم هنا `admin`)
   - **Password:** كلمة مرور قوية (6 أحرف على الأقل).
2. انسخ قيمة **User UID** للمستخدم الجديد.
3. **Firestore Database > Data > + Start collection**
   - **Collection ID:** `admins`
   - **Document ID:** الصق الـ UID
   - أضف الحقول:

     | الحقل | النوع | القيمة |
     |---|---|---|
     | `fullName` | string | اسمك الكامل |
     | `username` | string | `admin` (نفس الاسم الذي قبل @) |
     | `createdAt` | timestamp | الوقت الحالي |
     | `createdBy` | string | نفس الـ UID |
4. احفظ. الآن من التطبيق: **حساب Owner**، ثم اسم المستخدم `admin` وكلمة المرور.

بعد ذلك تضيف باقي المسؤولين من تبويب **المسؤولون** داخل التطبيق.

---

## 5. استخراج ملف APK

### الخيار أ: البناء التلقائي على GitHub (بدون تثبيت أي شيء)

المشروع يحتوي على ملف [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) يبني الـ APK تلقائيًا.

1. أنشئ مستودعًا جديدًا على <https://github.com/new>، ويفضّل أن يكون **Private**.
2. ارفع ملفات المشروع إليه. لا ترفع `firebase_config.json` و `google-services.json`، فملف `.gitignore` يستثنيهما تلقائيًا عند الرفع بـ git.
3. في المستودع: **Settings > Secrets and variables > Actions > New repository secret**
   - **Name:** `FIREBASE_CONFIG_JSON`
   - **Secret:** الصق **محتوى** ملف `firebase_config.json` كاملًا.
4. افتح تبويب **Actions**، ثم **Build Android APK**، ثم **Run workflow**. يبدأ البناء تلقائيًا أيضًا مع كل رفع جديد إلى `main`.
5. بعد انتهاء البناء (حوالي 10 دقائق) افتح التشغيل، وستجد في الأسفل **Artifacts** ثم `najm-al-dars-apk`. نزّله، وفكّ الضغط، وانقل `app-release.apk` إلى هاتفك وثبّته. قد يطلب منك الهاتف السماح بالتثبيت من مصادر غير معروفة.

> إذا فشل البناء، افتح الخطوة الحمراء في صفحة التشغيل لترى سبب الخطأ.

### الخيار ب: البناء على جهازك

بعد تجهيز `firebase_config.json`:

- **Windows:** شغّل `build_apk.bat`
- **macOS / Linux:** شغّل `./build_apk.sh`

الملف الناتج:
```
build/app/outputs/flutter-apk/app-release.apk
```

<details>
<summary>ماذا يفعل السكربت؟ (الأوامر يدويًا)</summary>

```bash
# 1) إنشاء ملفات Android (أول مرة فقط، ولا يمس ملفات lib/)
flutter create . --platforms=android --org com.najmaldars --project-name najm_al_dars
# 2) تنزيل الحزم
flutter pub get
# 3) ضبط اسم التطبيق وminSdk وصلاحية الإنترنت
dart run tool/configure_android.dart
# 4) توليد أيقونة التطبيق
dart run flutter_launcher_icons
# 5) البناء مع تمرير إعدادات Firebase
flutter build apk --release --dart-define-from-file=firebase_config.json
```
</details>

---

## 6. التشغيل أثناء التطوير

صِل هاتفك (مع تفعيل **USB debugging**) أو شغّل محاكيًا، ثم:
```bash
./run_dev.sh
# أو:
flutter run --dart-define-from-file=firebase_config.json
```
اضغط `r` لإعادة التحميل السريع بعد أي تعديل.

> إذا شغّلت التطبيق بدون `--dart-define-from-file` ستظهر شاشة "إعداد غير مكتمل"، وهذا متوقع.

الاختبارات: `flutter test`

---

## 7. هيكل المشروع وطريقة التعديل

```
lib/
├── main.dart                  نقطة البداية: تهيئة Firebase والمزوّدات
├── app.dart                   MaterialApp + العربية + RTL + السمات
├── config/app_config.dart     اسم التطبيق وإعدادات Firebase (من dart-define)
├── core/
│   ├── theme/                 الألوان (app_colors) والسمة والخطوط (app_theme)
│   ├── utils/                 التحقق من المدخلات، رسائل الأخطاء، تنسيق التواريخ
│   └── widgets/               أزرار، حقول، بطاقات، حركات، نوافذ تأكيد
├── models/                    Student, Owner, LessonCategory, Lesson
├── services/
│   ├── auth_service.dart      التسجيل والدخول وتغيير كلمة المرور وإنشاء المسؤولين
│   └── data_service.dart      كل عمليات Firestore
├── state/
│   ├── session_controller.dart  الجلسة والدخول التلقائي وتحديد نوع الحساب
│   └── theme_controller.dart    حفظ الوضع الليلي
└── screens/
    ├── gate/                  يختار الواجهة حسب حالة الجلسة
    ├── welcome/               الشاشة الرئيسية (طالب / Owner)
    ├── student/               شاشات الطالب وأقسامه الأربعة
    ├── owner/                 لوحة التحكم وإدارة الطلاب والمحتوى والمسؤولين
    └── shared/                شاشة تغيير كلمة المرور
firestore.rules                قواعد حماية قاعدة البيانات
tool/                          سكربتات مساعدة للبناء
test/                          اختبارات التحقق من المدخلات والمكوّنات
```

### تعديلات شائعة

| ما تريد تغييره | أين |
|---|---|
| الألوان | `lib/core/theme/app_colors.dart` |
| الخط العربي (الحالي Cairo) | `lib/core/theme/app_theme.dart`: استبدل `GoogleFonts.cairoTextTheme` بخط آخر مثل `tajawalTextTheme` أو `almaraiTextTheme` |
| اسم التطبيق داخل الواجهة | `lib/config/app_config.dart` |
| اسم التطبيق تحت الأيقونة | `tool/configure_android.dart` (المتغير `appLabel`) |
| الأيقونة | استبدل `assets/icon/app_icon.png` و `app_icon_foreground.png` (1024×1024) |
| رقم الإصدار | `pubspec.yaml`: السطر `version: 1.0.0+1`. زِد الرقم بعد `+` مع كل نسخة جديدة |
| شروط اسم المستخدم أو كلمة المرور | `lib/core/utils/validators.dart`، **وعدّل `firestore.rules` بما يطابقها** |

### إضافة حقل جديد للدرس (مثال)
1. أضف الحقل في `lib/models/lesson.dart` (داخل `fromDoc`).
2. أضفه في `addLesson` و `updateLesson` في `lib/services/data_service.dart`.
3. أضف حقل إدخال في `lib/screens/owner/lesson_form_screen.dart` واعرضه في `lib/screens/student/lesson_details_screen.dart`.
4. **مهم:** أضف اسم الحقل إلى قوائم `hasOnly` و `hasAll` الخاصة بالدروس في `firestore.rules`، ثم انشر القواعد من جديد. وإلا سترفض قاعدة البيانات الحفظ برسالة "ليست لديك صلاحية".

---

## 8. قاعدة البيانات والحماية

| المجموعة | المحتوى | من يقرأ | من يكتب |
|---|---|---|---|
| `users/{uid}` | fullName, username, role, completedLessons, createdAt, lastLoginAt | الطالب نفسه + المسؤولون | الطالب نفسه فقط (الاسم، آخر دخول، الدروس المكتملة) |
| `admins/{uid}` | fullName, username, createdAt, createdBy | المسؤول نفسه + المسؤولون | المسؤولون فقط |
| `categories/{id}` | name, createdAt | أي مستخدم مسجّل | المسؤولون فقط |
| `lessons/{id}` | title, content, categoryId, createdAt, updatedAt | أي مستخدم مسجّل | المسؤولون فقط |

**ما الذي تمنعه القواعد:**
- لا يستطيع أحد منح نفسه صلاحية المسؤول.
- لا يستطيع طالب قراءة بيانات طالب آخر أو تعديلها.
- لا يستطيع الطالب تغيير اسم المستخدم أو نوع الحساب أو تاريخ التسجيل.
- لا يستطيع المسؤول سحب صلاحيته بنفسه، حتى لا تبقى اللوحة بلا مسؤول.
- يُرفض أي حقل غير متوقع، وأي قيم بطول غير مسموح.

**البيانات الحساسة:** لا توجد كلمات مرور ولا مفاتيح داخل الكود. إعدادات Firebase تُمرَّر وقت البناء من ملف مستثنى من git أو من GitHub Secrets. كلمات المرور يديرها Firebase Auth ولا تُخزَّن في قاعدة البيانات.

> لنشر القواعد من سطر الأوامر بدل لوحة التحكم (اختياري): ثبّت `firebase-tools`، ثم `firebase login`، ثم `firebase deploy --only firestore:rules --project <PROJECT_ID>`.

---

## 9. ملاحظات مهمة

- **الإنترنت مطلوب:** للدخول وتحميل الدروس. يحتفظ Firestore بنسخة محلية تعرض آخر بيانات محمّلة إذا انقطع الاتصال. الخط العربي يُنزَّل مرة واحدة عند أول تشغيل مع الإنترنت، ثم يُحفظ على الجهاز.
- **توقيع التطبيق وتحديثه:** الـ APK يُوقَّع حاليًا بمفتاح تطوير (debug). على جهازك يبقى المفتاح ثابتًا، فتستطيع تثبيت النسخ الجديدة فوق القديمة. أما البناء على GitHub فيستخدم مفتاحًا مختلفًا في كل مرة، لذلك قد تحتاج إلى حذف النسخة القديمة من الهاتف قبل تثبيت الجديدة. قبل النشر على Google Play أنشئ مفتاح توقيع خاصًا بك. الشرح الرسمي: <https://docs.flutter.dev/deployment/android#sign-the-app>
- **حذف حساب طالب نهائيًا:** غير متاح من التطبيق حسب المتطلبات. يمكن ذلك من Firebase Console: احذف المستخدم من Authentication، ومستنده من `users`.
- **نسيان كلمة المرور:** الحسابات بدون بريد حقيقي، لذلك لا يصل رابط استعادة كلمة المرور. الحل: احذف المستخدم من **Authentication** ومستنده من `users` في Firebase Console، فيصبح اسم المستخدم متاحًا ليُنشئ الطالب حسابًا جديدًا بنفس الاسم. (ملاحظة: سيُفقد سجل الدروس المكتملة.)
- **البحث عن الطلاب:** يتم داخل التطبيق على القائمة المحمّلة، وهو مناسب لآلاف الطلاب. للأعداد الكبيرة جدًا يُنصح لاحقًا بالتقسيم إلى صفحات (pagination).
- **مستقبل Material في Flutter:** بدءًا من Flutter 3.50 أصبحت مكتبة `package:flutter/material.dart` المدمجة **مُهمَلة (deprecated)** لصالح الحزمة المستقلة `material_ui`. المكتبة ما زالت تعمل بالكامل، والمشروع يستخدمها لأن حزمًا يعتمد عليها مثل `google_fonts` لم تنتقل بعد. قد يُظهر `flutter analyze` تنبيهات من نوع `deprecated_member_use`، وهي لا تمنع البناء. عندما تنتقل الحزم شغّل `dart fix --apply --code=migrate_design_widgets`. التفاصيل: <https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui>
- **تحديث الحزم مستقبلًا:** `flutter pub upgrade --major-versions` ثم `flutter test` ثم جرّب التطبيق.
