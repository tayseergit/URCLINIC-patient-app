# URCLINIC: تطبيق المرضى (Flutter)

نسخة عرض (Demo) للعميل عبر TestFlight: **واجهات فقط، بدون سيرفر، بيانات وهمية.**

## مصدر الحقيقة
- التصميم: [docs/demo/](docs/demo/)، نسخة محلية من ديمو الـ Artifact. فيه ملف HTML لكل شاشة أو حالة.
  - المجلد مستثنى من Git حالياً (`.gitignore`). إن لم يكن موجوداً، يُنزَّل من الرابط الأصلي.
  - الرابط الأصلي: https://claude.ai/artifact/RV4XNEDtUaEcXb6x5n4L5J
- قائمة الشاشات وحالة الإنجاز: [docs/SCREENS.md](docs/SCREENS.md). **حدّثها بعد كل شاشة.**
- التنقل والمسارات: [docs/NAVIGATION.md](docs/NAVIGATION.md).
- الروابط الخام لكل شاشة: [docs/demo-links.json](docs/demo-links.json).
- الألوان والمقاسات: [docs/demo/shared/patient-tokens.css](docs/demo/shared/patient-tokens.css).
- المكونات (الكلاسات `up-*`): [docs/demo/ds/urclinicpatient/components/bundle.css](docs/demo/ds/urclinicpatient/components/bundle.css).
- قواعد العمل: [../../docs/Project-Knowledge-Base/](../../docs/Project-Knowledge-Base/).

## طريقة العمل (لتوفير التوكنز)
- وحدة واحدة (A, B, C...) في كل جلسة. اقرأ ملفات الديمو الخاصة بهذه الوحدة فقط.
- لا تقرأ `bundle.css` كاملاً. ابحث فيه بـ grep عن الكلاس المطلوب (مثل `.up-card`).
- لا تقرأ ملفات الحالات المؤجلة (النوع «حالة» أو «EN» في SCREENS.md).
- بعد كل وحدة: `flutter analyze`، ثم تحديث SCREENS.md، ثم commit.

## النطاق الحالي
- **نبنيه:** الشاشات من النوع «الآن» في SCREENS.md (75 ملفاً)، وهي كل ما يمكن الوصول إليه بروابط الديمو بدءاً من A2-Login. **الروابط تشمل `<a href>` و`onclick="location.href=…"`**.
- **مؤجل:** التحميل، الفراغ، الأخطاء، Offline، التحقق من الحقول، اللغة الإنجليزية، Push، والحالات التي لا يوصل إليها رابط.
- **التنقل مطابق للديمو حرفياً. لا تُضِف أي رابط من عندك.**
  - الزر الذي لا يملك رابطاً في الديمو يظهر بدون أي فعل: لا تنقل ولا SnackBar.
- **التفاعل داخل الشاشة نفسها مسموح**، مثل اختيار وقت، أو «أنا / مريض تابع»، أو قائمة العلاقة، أو الكتابة.
- **النماذج:** لا تحقق من المدخلات. الزر ينقل مباشرة. رمز OTP ينقل عند إدخال أي رمز.
- **البيانات الوهمية:** نفس بيانات الديمو حرفياً (أسماء ونصوص وتواريخ وأرقام)، مثل «عيادة تجريبية ١» و«د. طبيب تجريبي ١» و«مريم».
- **الخريطة (C3):** صورة ثابتة عليها نقاط الفروع. لا Google Maps ولا صلاحية موقع.
- **البداية:** A2-Login. A1-Splash تُضبط لاحقاً كـ native splash.

## قواعد التصميم
- RTL، العربية فقط حالياً. كل النصوص في ملف واحد (`lib/core/strings/`) حتى تُضاف الإنجليزية لاحقاً.
- النصوص منسوخة من الديمو حرفياً (لهجة خليجية).
- الأرقام هندية (٠١٢٣). الهاتف والإيميل LTR.
- البلد الكويت: هاتف 8 أرقام، ومناطق الكويت.
- الخط Cairo (400 / 500 / 600 / 700).
- كل الألوان والمسافات والزوايا من `AppColors` و`AppSpacing` و`AppRadius` (مأخوذة من tokens). **لا ألوان مكتوبة مباشرة داخل الشاشات.**
- خلفية الصفحة `#f7f5f1`، والبطاقات بيضاء، واللون الأساسي `#0074ad`.
- ارتفاع الحقول والأزرار 52، وأقل مساحة لمس 44، وارتفاع الشريط السفلي 68.

## البنية
```
lib/
  core/      theme/ router/ strings/ widgets/ utils/
  data/      models/ mock/ repositories/
  features/<feature>/  cubit/ view/ widgets/
  (features: auth, home, offers, search, map, clinic, booking, emergency, appointments, notifications, profile, patients, settings)
```
- **إدارة الحالة: Bloc عبر Cubit فقط** (`flutter_bloc`). Cubit واحد لكل شاشة أو تدفق، مع State غير قابلة للتعديل (`equatable`).
- الشاشات تأخذ البيانات من Repositories (وهمية) عبر الـ Cubit، وليس من بيانات مكتوبة داخل الـ Widget.
- التنقل بـ `go_router`، مع `StatefulShellRoute` للتبويبات الثلاثة. المسارات في `lib/core/router/app_routes.dart`.
- الأيقونات: SVG منسوخ من الديمو في `AppIcons` (`lib/core/widgets/app_icon.dart`)، ونستخدم `AppIcon(AppIcons.x)`. لا نستخدم أيقونات Material.

## المكونات المشتركة (استخدمها، لا تكررها)
| الديمو | Flutter |
|---|---|
| `.up-hd` / `.up-ibtn` | `AppHeader` / `AppIconButton` (app_header.dart) |
| `.up-btn` / `.up-link` / `.up-add` | `AppButton(variant:)` / `AppLink` / `AppAddButton` (app_button.dart) |
| `.up-f` / `.up-tel` | `AppField` + `AppTextField` / `AppPhoneField` (app_field.dart) |
| `.up-card` `.up-sec` `.up-kv` `.up-list` `.up-item` `.up-note` `.up-avatar` `.up-thumb` | app_surfaces.dart |
| `.up-tag` `.up-seg` `.up-box` `.up-radio` `.up-tog` | `AppTag` `AppSegmented` `AppCheckbox` `AppRadio` `AppToggle` (app_controls.dart) |
| `.up-sheet` `.up-x` `.up-dlg` `.up-toast` | `showAppSheet` `AppCloseButton` `showAppDialog` `showAppToast` (app_overlays.dart) |
| `.up-coupon` `.up-clinic` `.up-appt` | `OfferCoupon` `ClinicTile` `AppointmentCard` (widgets/cards/) |

- **`onPressed: null` في `AppButton` وباقي المكونات = زر بلا فعل لكن شكله فعّال**، تماماً مثل الديمو. للمظهر المعطّل استخدم `disabled: true`.
- **التواريخ:** `ArDate` في `core/utils/ar_date.dart`، تعطي نفس صيغة الديمو، مثل «الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً».
- **البيانات:** `MockData` في `data/mock/mock_data.dart` (منسوخة من الديمو). الشاشات تقرؤها عبر الـ Repositories فقط:
  - `AuthRepository`
  - `ClinicRepository`
  - `AppointmentRepository`
  - `NotificationRepository`
  - `ProfileRepository`

## الشاشات المؤقتة (lib/dev/)
- كل مسار يعرض حالياً `PlaceholderScreen`، وفيها أزرار مطابقة لروابط الديمو (`demo_catalog.g.dart` المولَّد).
- عند بناء شاشة حقيقية:
  - في `app_router.dart` استبدل الـ builder بالشاشة الحقيقية.
  - انقل منطق التنقل من `DemoNav` إلى الشاشة: push للأمام، وpop للرجوع، وgo للتبويبات ونهاية التدفق.
  - الـ Sheets تُفتح بـ `showModalBottomSheet` من الشاشة نفسها.
- بعد بناء كل الشاشات احذف `lib/dev/` بالكامل.

## Git
- الفرع: `feature/patient-app`. الـ commit لكل وحدة.
