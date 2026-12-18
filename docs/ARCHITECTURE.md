# قواعد المعمارية (إلزامية لأي كود جديد)

هدفها: بنية نظيفة وثابتة. أي ملف جديد يلتزم بها، وأي مخالفة قديمة تُصلَح عند لمس الملف.

## 1. أين يوضع كل شيء

```
lib/
  core/       theme/ router/ l10n/ network/ error/ storage/ utils/ widgets/   (مشترك بين الـ features فقط)
  data/
    models/         كل الـ Models والـ Entities (Equatable، بدون منطق شاشة)
    datasources/    مصادر البيانات البعيدة (Dio) إن لزم فصلها عن الـ Repository
    repositories/   كل الـ Repositories (abstract + implementation + mock)
    mock/           البيانات الوهمية
  features/<feature>/
    cubit/          Cubit + State (+ مساعدات منطقية مثل validators)
    view/           الشاشة فقط (Screen)
    widgets/        كل الودجات الخاصة بالـ feature
```

**ممنوع** وجود مجلد `data/` أو `domain/` داخل أي feature. الـ Models والـ Repositories كلها في `lib/data/`.

## 2. Repositories
- كل Repository (abstract أو implementation أو mock) داخل `lib/data/repositories/` فقط.
- Repository واحد لكل مجال، وطلب شبكة واحد لكل بيانات مطلوبة معاً. ممنوع استدعاء نفس الـ endpoint من مكانين لنفس الشاشة.
- الـ Repository يحوّل JSON إلى Models. لا يعرف شيئاً عن الـ UI.
- الـ Repository يُسجَّل في `app.dart` ويُقرأ بـ `context.read` **داخل `create:` الخاص بـ BlocProvider فقط**.

## 3. Cubit = كل المنطق
- كل منطق الشاشة في الـ Cubit: الاستدعاءات، التحميل، الفلترة، الترتيب، الحالات، التحقق، الحساب.
- State غير قابلة للتعديل (`Equatable`)، وفيها `status` (`loading / ready / failure`) لأي شاشة تجلب بيانات.
- الـ Cubit لا يستورد `material` ولا يعرف `BuildContext`. (الاستثناء الوحيد: `TextEditingController` في cubit النماذج إن وُجد.)
- الأخطاء: `developer.log` أو `Failure`، **وليس** `addError` (في debug يرمي استثناء).
- الشاشة تستدعي دوال الـ Cubit وتعرض الـ State. لا `await` على Repository داخل الـ view.

## 4. View و Widgets
- ملف `view/` يحتوي كلاس الشاشة (Screen) + الـ `BlocProvider` + جسم الشاشة الخاص `_XView` (وما يلزم من `_XBody` لحالة التحميل/المحتوى). لا ودجات أخرى فيه.
- كل ودجت (حتى الخاص بالشاشة) في `features/<feature>/widgets/` بملف مسمّى باسمه.
- الودجت لا يجلب بيانات ولا يقرأ Repository. يستقبل البيانات والـ callbacks عبر الـ constructor أو يقرأ State من الـ Cubit.
- `StatefulWidget` فقط لحالة واجهة محضة (controllers، focus، animation).
- ودجت يُستخدم في أكثر من feature يُنقل إلى `core/widgets/`.

## 5. التحميل
- أي شاشة تجلب بيانات تعرض **Skeleton/Shimmer** يطابق تخطيطها أثناء `loading`، وليس صفحة فارغة.
- الـ Skeleton ودجت في `features/<feature>/widgets/`، ويبني على `AppShimmer` من `core/widgets/app_shimmer.dart`.
- التحديث بالسحب (refresh) لا يعيد الـ Skeleton، بل يحدّث بصمت.

## 6. عام
- لا ألوان مكتوبة مباشرة: `AppColors` و`AppSpacing` و`AppRadius`.
- النصوص من ملفي `lib/l10n/app_ar.arb` و`app_en.arb` عبر `context.l10n`، لا نص مكتوب داخل الشاشات. أرقام الجمل بـ `context.digits(n)`.
- `flutter analyze` بدون أخطاء ولا تحذيرات قبل كل commit.

## مخالفات معروفة (للإصلاح لاحقاً عند لمس الملف)
- **منطق داخل view:** `notifications_screen` (`_load`, `markAllRead`)، `booking_summary_screen` و`emergency_screens` (`AppointmentRepository.book`)، `search_screen` (`searchFilterOptions`)، `settings_screens` (`ProfileRepository`).
- **ودجات داخل `view/`:** `booking_screen` (6)، `settings_screens` (5)، `map_screen` (5)، `search_screen` (4)، `signup_screen` (`_Group`, `_NameField`)، وغيرها.
- **مجلدات ناقصة:** `widgets/` في appointments, booking, map, notifications, patients, profile. و`cubit/` في map وsettings.
- ✅ تم: auth وhome.
