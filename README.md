# دليل أطباء أسوان (Doctor Directory - Aswan)
> مشروع تطبيق دليل الرعاية الصحية الرقمية بمحافظة أسوان - الأكاديمية العربية للعلوم والتكنولوجيا والنقل البحري (AASTMT)

---

## 👥 فريق العمل (Team Members)
1. **محمد مصطفى عدلي** (241009155)
2. **أحمد شحات محمد** (241009003)
3. **أبوبكر حسين عبادي** (241008591)
4. **عبد الله أحمد عبد الله عتيتو** (241008540)
5. **عبد الرحمن عاطفي سعيد** (241008762)
6. **محمد علي عبد الحميد معوض** (241008641)
7. **محمود باهر عبد اللاه** (241009353)
8. **عمرو سيد** (241009083)
9. **عبد الباري يسري عبد الباري** (241008547)

---

## 📱 فكرة التطبيق والهدف (App Proposal & Value)
تطبيق خفيف وسريع يربط أهالي محافظة أسوان والمراكز المجاورة بالأطباء والعيادات المعتمدة من نقابة الأطباء.
* **بدون نظام حجز مسبق**: لا وساطة ولا تعقيدات، اتصال هاتفي مباشر أو محادثة واتساب فورية مع العيادة.
* **بدون تسجيل دخول للمرضى**: تصفح وبحث فوري ومجاني بالكامل.
* **إشراف ورقابة إدارية ونقابية**: تدقيق تراخيص الأطباء والموافقة عليهم عبر لوحة الإدارة قبل ظهورهم في الدليل العام.

---

## ✨ المميزات حسب دور المستخدم (Features by Role)
* **الزائر / المريض (بدون تسجيل دخول)**:
  * تصفح الأطباء المعتمدين حسب التخصص أو منطقة أسوان (`HomeScreen`, `SearchResultsScreen`) مع عدادات ديناميكية حقيقية لعدد الأطباء المتاحين.
  * تصفية النتائج حسب التخصص، المنطقة، وحالة التواجد (`isCurrentlyOpen`: حساب تلقائي لحالة **"مفتوح الآن"** من الوقت واليوم الحاليين وجدول العمل وحالة الإجازة).
  * عرض الملف التفصيلي للطبيب (`DoctorProfileScreen`)، ومشاركة بيانات الطبيب بنسخها إلى الحافظة (`Clipboard`)، والاتصال المباشر أو مراسلة واتساب أو فتح الموقع على الخرائط، مع تتبع آمن للإحصائيات عبر دالة RPC (`increment_doctor_metric`).
* **الطبيب (Supabase Auth - `doctor`)**:
  * تسجيل الدخول بحساب موثق (`DoctorLoginScreen`) أو إرسال طلب انضمام جديد (`DoctorRegisterScreen`) ينشئ حساباً في `auth.users` وسجلاً معلقاً في `doctors` و `admin_requests` مع إمكانية إرفاق صورة كارنيه النقابة.
  * ربط آمن لحسابات الأطباء المبدئية عند تسجيل الدخول عبر دالة `link_my_doctor_profile()`.
  * متابعة إحصائيات العيادة الحقيقية (`profile_views`, `direct_calls`, `whatsapp_chats`) في `DoctorDashboardScreen`.
  * رفع وتحديث الصورة الشخصية (`doctor-photos`) وصورة كارنيه النقابة (`syndicate-cards`) عبر `image_picker` و Supabase Storage، وتعديل بيانات التواصل وساعات العمل، وتبديل حالة الإجازة مع إعادة حساب `isCurrentlyOpen` تلقائياً، وإرسال طلبات تعديل البيانات الحساسة للإدارة.
* **الإدارة (Supabase Auth - `admin`)**:
  * تسجيل الدخول بنفس بوابة الدخول مع توجيه تلقائي حسب `public.profiles.role` إلى `AdminDashboardScreen`.
  * مراجعة طلبات التسجيل الجديدة وطلبات تعديل البيانات، ومعاينة صورة كارنيه النقابة عبر رابط موقّع مؤقت (`createSignedUrl`)، والموافقة أو الرفض مع تحديث فوري في قاعدة البيانات.
  * إضافة التخصصات الطبية وحذفها مع نافذة تأكيد وتحذير واضح بعدد وأسماء الأطباء المرتبطين بالتخصص قبل الحذف.

---

## 📸 لقطات من التطبيق (Screenshots)

| الشاشة الرئيسية (`HomeScreen`) | نتائج البحث والتصفية (`SearchResultsScreen`) | الملف التعريفي للطبيب (`DoctorProfileScreen`) |
| :---: | :---: | :---: |
| ![HomeScreen](image/HomeScreen.jpeg) | ![SearchResultsScreen](image/SearchResultsScreen.jpeg) | ![DoctorProfileScreen](image/Doctor%20Profile%20Screen.jpeg) |

| دخول الأطباء والإدارة (`DoctorLoginScreen`) | دخول الأطباء - نموذج الدخول | تسجيل طبيب جديد (`DoctorRegisterScreen`) |
| :---: | :---: | :---: |
| ![DoctorLoginScreen](image/DoctorLoginScreen.jpeg) | ![DoctorLoginForm](image/Doctor%20Login%20Screen.jpeg) | ![DoctorRegisterScreen](image/DoctorRegisterScreen.jpeg) |

| لوحة تحكم الطبيب (`DoctorDashboardScreen`) | تعديل ملف العيادة (`EditProfileScreen`) | لوحة تحكم الأدمن (`AdminDashboardScreen`) |
| :---: | :---: | :---: |
| ![DoctorDashboardScreen](image/DoctorDashboardScreen.jpeg) | ![EditProfileScreen](image/Edit%20Profile%20Screen.jpeg) | ![AdminDashboardScreen](image/AdminDashboardScreen.jpeg) |

---

## 🎨 نظام التصميم (Design System)
* **الألوان الرسمية (`AppColors`)**:
  - **أزرق بترولي أساسي (Teal)**: `#0F766E`
  - **أزرق تقني مساعد (Blue)**: `#2563EB`
  - **أخضر الإتاحة والواتساب (Green)**: `#16A34A`
  - **كهرماني التدقيق والانتظار (Amber)**: `#F59E0B`
  - **أحمر الطوارئ والرفض (Red)**: `#DC2626`
  - **الخلفية والأرضيات (Canvas)**: `#F8FAFC`
* **الخطوط واللغة**: `Cairo` و `Tajawal` عبر `google_fonts` مع دعم كامل للغة العربية (RTL `ar_EG`) وتصميم متجاوب خالٍ من مشاكل الـ Overflow على الشاشات الضيقة (`360dp`).

---

## 🗄️ البنية الخلفية وقاعدة البيانات (Supabase Backend & Architecture)
تم ربط التطبيق بـ **Supabase** (PostgreSQL + Auth + Storage + RPC) مع فصل كامل للطبقات:
* **طبقة البيانات (`SupabaseDataService`)**: تتعامل مع Supabase Auth، وجداول PostgreSQL، ورفع الملفات إلى Storage، ودوال RPC (`increment_doctor_metric`, `link_my_doctor_profile`).
* **طبقة إدارة الحالة (`Provider`)**: `AuthService` (جلسة المستخدم والدور) و `DirectoryRepository` (البيانات، البحث، رفع الصور، والعمليات غير المتزامنة مع التحقق من الصفوف المتأثرة وحالات التحميل والخطأ).
* **طبقة التهيئة الآمنة (`SupabaseConfig`)**: تقرأ `SUPABASE_URL` و `SUPABASE_ANON_KEY` عبر `--dart-define-from-file=.env` دون تخزين أي مفاتيح سرية في الكود، وترفض تسجيل الدخول إذا لم تكن إعدادات Supabase مهيأة.
* **جداول قاعدة البيانات والحماية (`supabase/schema.sql`)**:
  - `public.profiles`: ربط `auth.users` بدور المستخدم (`doctor` / `admin`) مع Trigger تلقائي `handle_new_user` يفرض دور `'doctor'` افتراضياً.
  - `public.specialties` و `public.areas`: التخصصات الطبية ومناطق أسوان.
  - `public.doctors`: بيانات الأطباء والعيادات، الحالة، الإجازة، والإحصائيات، مع Trigger `protect_doctor_protected_columns` لمنع التعديل غير المصرح به على `status` أو `is_verified` أو العدادات.
  - `public.admin_requests`: طلبات الانضمام وتعديل البيانات الحساسة.
  - **Row Level Security (RLS)**: سياسات حماية تتيح للعامة قراءة الأطباء المعتمدين فقط، وللطبيب تعديل ملفه فقط، وللأدمن صلاحيات المراجعة والاعتماد الكاملة.
  - **Storage Buckets**: `doctor-photos` (قراءة عامة، رفع وتحديث لصاحب المجلد `auth.uid()`) و `syndicate-cards` (خاص لصاحب المجلد والأدمن فقط مع معاينة عبر `createSignedUrl`).

---

## 📦 الحزم المستخدمة (Packages Used)
* `provider` — إدارة الحالة (State Management)
* `supabase_flutter` — الاتصال بـ Supabase (PostgreSQL, Auth, Storage, RPC)
* `image_picker` — اختيار الصور الشخصية وصور كارنيه النقابة لرفعها إلى Supabase Storage
* `google_fonts` — خطوط Cairo و Tajawal
* `url_launcher` — الاتصال الهاتفي، واتساب، وفتح خرائط Google
* `intl` & `flutter_localizations` — دعم العربية (`ar_EG`) وتنسيق التواريخ
* `cupertino_icons` & `flutter_lints`

---

## 🏗️ هيكلية المشروع (Project Structure)

```text
├── .env.example                       # قالب متغيرات البيئة (بدون أسرار)
├── image/                             # لقطات شاشة التطبيق النهائية
├── supabase/
│   └── schema.sql                     # سكربت إنشاء الجداول، RLS، التريجرز، Storage، والبيانات الأولية
├── admin_portal/                      # بوابة الإدارة الويب المستقلة (Phase 1/2)
├── docs/
│   ├── Aswan_Doctor_Project_Documentation.pdf
│   └── PHASE3_REPORT_NOTES.md         # ملخص تقني للمرحلة الثالثة والتقرير النهائي
└── lib/
    ├── main.dart                      # تهيئة SupabaseConfig و MultiProvider واللغة العربية
    ├── config/
    │   └── supabase_config.dart       # قراءة SUPABASE_URL و SUPABASE_ANON_KEY بأمان
    ├── constants/
    │   ├── app_colors.dart            # لوحة الألوان الرسمية
    │   └── app_theme.dart             # ثيم التطبيق والخطوط
    ├── models/
    │   ├── doctor.dart                # نموذج الطبيب مع fromJson / toJson و isCurrentlyOpen
    │   ├── specialty.dart             # نموذج التخصص مع fromJson / toJson
    │   └── admin_request.dart         # نموذج طلبات الإدارة مع fromJson / toJson
    ├── services/
    │   ├── supabase_data_service.dart # طبقة الاتصال المباشر بـ Supabase و Storage
    │   ├── directory_repository.dart  # مزود البيانات والبحث وعمليات CRUD
    │   ├── auth_service.dart          # المصادقة وإدارة الجلسات والأدوار
    │   └── launcher_helper.dart       # الاتصال الهاتفي، الواتساب، والخرائط
    └── screens/
        ├── splash_screen.dart
        ├── common/widgets/
        ├── home/home_screen.dart
        ├── search/search_results_screen.dart
        ├── doctor/
        │   ├── doctor_profile_screen.dart
        │   ├── doctor_login_screen.dart
        │   ├── doctor_register_screen.dart
        │   ├── doctor_dashboard_screen.dart
        │   └── edit_profile_screen.dart
        └── admin/admin_dashboard_screen.dart
```

---

## 🚀 كيفية التشغيل والإعداد (Setup & How to Run)

### 1. تثبيت الحزم
```bash
flutter pub get
```

### 2. إعداد ملف البيئة (`.env`)
1. انسخ `.env.example` إلى `.env`:
   ```bash
   cp .env.example .env
   ```
2. ضع قيم مشروع Supabase الخاصة بك داخل `.env`:
   ```env
   SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
   SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
   ```
   > **ملاحظة أمنية:** ملف `.env` مضاف إلى `.gitignore` ولا يتم رفعه أبداً إلى GitHub.

### 3. تجهيز قاعدة البيانات على Supabase
نفّذ محتوى [`supabase/schema.sql`](supabase/schema.sql) داخل **Supabase SQL Editor** لإنشاء الجداول، سياسات RLS، سياسات Storage، الدوال، والبيانات الأولية.

### 4. تشغيل التطبيق
```bash
# التشغيل مع ربط Supabase
flutter run --dart-define-from-file=.env

# أو تحديد جهاز معين (Chrome / Android)
flutter run -d chrome --dart-define-from-file=.env
flutter run -d android --dart-define-from-file=.env
```

### 5. بناء ملف APK النهائي
```bash
flutter build apk --release --dart-define-from-file=.env
```

### 6. فحص الكود والاختبارات
```bash
flutter analyze
flutter test
```

---

## 📝 ملاحظات الاختبار (Testing Notes)
* **تأكيد البريد الإلكتروني وحد الإرسال (Supabase Auth Email Rate Limits)**: عند اختبار تسجيل حسابات أطباء جديدة بشكل متكرر، قد يفرض Supabase حد إرسال رسائل التأكيد. أثناء التطوير والاختبار، يُنصح بتعطيل **Confirm email** مؤقتاً من لوحة Supabase (`Authentication → Providers → Email`) لتسجيل الدخول المباشر فور إنشاء الحساب.
* **التشغيل بدون `.env`**: إذا تم تشغيل التطبيق بدون تمرير `--dart-define-from-file=.env`، يقوم `SupabaseConfig` بتسجيل تحذير آمن وتشغيل واجهة الزائر دون انهيار، مع رفض محاولات تسجيل الدخول برسالة واضحة.
