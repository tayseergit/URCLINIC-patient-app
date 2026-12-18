# خطة الترجمة واللغة (ARB + gen-l10n)

> الحالة: **نُفِّذت المراحل 1 و2 و3 و5، والمرحلة 4 جزئياً (بقي فحص RTL/LTR عند التبديل وجعل `ArDate` يتبع اللغة)** (تبديل اللغة في شاشة الإعدادات كان موجوداً أصلاً). الإنجليزية: فقط النصوص التي كانت موجودة أصلاً في `AuthLocalizations` وملفات JSON؛ الباقي يرجع للعربي حتى تُضاف ترجمته.

## 1. الوضع الحالي (المشكلة)
ثلاثة أنظمة نصوص متوازية ومكررة:

| النظام | الملف | المشكلة |
|---|---|---|
| `AppStrings` و١٣ كلاساً آخر (`HomeStrings`, `BookingStrings`…) | `lib/core/strings/app_strings.dart` | عربي فقط، `static const`، يستعمله نحو ٣٠ ملفاً |
| `AuthLocalizations` | `lib/core/strings/auth_localizations.dart` | `isEnglish ? … : …`، اللغتان في سطر واحد |
| JSON عبر `AppLocaleCubit.text('key')` | `assets/i18n/ar.json` و`en.json` (٥٨ مفتاحاً) | مفاتيح نصية بلا فحص وقت البناء |

نصوص مكررة بين الأنظمة: `showPassword`, `pickDate`, `male`, `firstName`, `password`…

## 2. القرار
**ARB مع `flutter gen-l10n`.**
- الملفان الرئيسيان: `lib/l10n/app_ar.arb` (الأصل / template) و`lib/l10n/app_en.arb`.
- الاستعمال: `context.l10n.loginTitle`. المفتاح الخاطئ = خطأ في التحليل، لا نص غريب على الشاشة.
- المتغيرات `{name}` والجمع `{count, plural, …}` مدعومان، فلا حاجة لـ ternary يدوية.
- الحزم موجودة (`intl` و`flutter_localizations`). تلزم فقط `generate: true` وملف `l10n.yaml`.
- `AppLocaleCubit` يبقى لحفظ اللغة وتبديلها (`Locale`) فقط. تُحذف منه `text()` و`_loadStrings`.

## 3. قواعد المفاتيح
- camelCase مسبوق باسم الميزة: `authLoginTitle`, `homeGreeting`, `bookingConfirmButton`.
- المشترك بادئته `common`: `commonBack`, `commonMale`, `commonPassword`.
- لا نص مكرر: نصان بنفس المعنى = مفتاح `common*` واحد.
- ملفا ARB بنفس الترتيب والأقسام (Common ← Auth ← Home ← …).
- الأرقام والتواريخ تبقى في `ArDate` و`arabic_digits.dart` (تنسيق لا نصوص)، وتُراجع لاحقاً لتتبع اللغة.
- بيانات `MockData` تبقى عربية (ستأتي من السيرفر لاحقاً).

## 4. المراحل
كل مرحلة commit مستقل، ويجب أن يعمل التطبيق بعدها، ثم `flutter analyze`.

### المرحلة 1: التجهيز
- [x] إضافة `generate: true` تحت `flutter:` في `pubspec.yaml`.
- [x] إنشاء `l10n.yaml` (`arb-dir: lib/l10n`, `template-arb-file: app_ar.arb`, `output-localization-file: app_localizations.dart`, `nullable-getter: false`).
- [x] إنشاء `app_ar.arb` و`app_en.arb` بمفتاح تجريبي واحد.
- [x] إضافة امتداد `context.l10n` في `lib/core/l10n/`.
- [x] ربط `AppLocalizations.delegate` و`supportedLocales` في `lib/app.dart`.

### المرحلة 2: ترحيل Auth (الذي يعمل بلغتين أصلاً)
- [x] نقل نصوص `AuthLocalizations` وملفات JSON إلى ARB بمفاتيح `auth*` و`common*`.
- [x] استبدال `AuthLocalizations.of(context)` (١١ موضعاً) و`cubit.text(...)`.
- [x] تحويل `failure.localizationKey` (مفاتيح الأخطاء) إلى دالة تعيد `String` من `AppLocalizations`.
- [x] حذف `auth_localizations.dart` و`assets/i18n/*` و`text()`/`_loadStrings`، وإزالة `assets/i18n/` من `pubspec.yaml`.

### المرحلة 3: ترحيل `AppStrings` كلاساً كلاساً
الترتيب: `AppStrings` (Common) ← `HomeStrings` ← `OffersStrings` ← `ClinicStrings` ← `PickerStrings` ← `BookingStrings` ← `EmergencyStrings` ← `SearchStrings` ← `MapStrings` ← `AppointmentsStrings` ← `NotificationsStrings` ← `ProfileStrings` ← `SettingsStrings` ← `WidgetStrings`.
- [x] لكل كلاس: نقل النصوص إلى ARB (عربي + إنجليزي معاً)، واستبدال المراجع، وحذف الكلاس.
- [x] النصوص ذات المتغيرات (مثل `codeSentTo`) تتحول إلى placeholders، والجمع إلى `plural`.
- [x] لا يبقى `const` في الودجات التي صارت تقرأ من `context.l10n` (إزالة `const` عند الحاجة).

### المرحلة 4: اللغة والاتجاه
- [x] ربط شاشة اللغة في `settings_screens.dart` بـ `AppLocaleCubit.setLanguage`.
- [ ] التحقق من RTL/LTR عند التبديل، وبقاء الهاتف والإيميل LTR.
- [ ] جعل `ArDate` والأرقام الهندية تتبعان اللغة (أرقام عربية فقط في `ar`).

### المرحلة 5: التنظيف والتوثيق
- [x] حذف `lib/core/strings/` بالكامل.
- [x] اختبار يتأكد أن `app_ar.arb` و`app_en.arb` لهما المفاتيح نفسها.
- [x] تحديث `CLAUDE.md` (قاعدة «كل النصوص في `lib/core/strings/`» ← «في ملفي ARB») و`docs/ARCHITECTURE.md` و`docs/SCREENS.md`.

## 5. معيار الاكتمال
- لا نص عربي أو إنجليزي مكتوب داخل ملفات `lib/` (عدا `MockData`): `grep` على الحروف العربية في `lib/` لا يعيد إلا `mock_data.dart` وملف `app_ar.arb`.
- `flutter analyze` نظيف، وتبديل اللغة يعمل في كل الشاشات.
- ملفا ARB متطابقا المفاتيح.

## 6. المخاطر
- **حجم الترحيل:** نحو ٣٠٠ نص و٥٥ موضع استعمال. نقسمه على commits صغيرة لتجنب التعارضات.
- **إزالة `const`:** تغيّر كثيراً من الودجات، فتُراجع مع التحليل بعد كل كلاس.
- **ترجمة إنجليزية ناقصة:** تُكتب أثناء الترحيل لا بعده، وتُراجع لغوياً عند الانتهاء.
