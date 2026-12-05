import '../utils/arabic_digits.dart';

/// All UI text lives here (copied verbatim from the demo) so English can be
/// added later without touching screens. Grouped by feature.
abstract final class AppStrings {
  static const appName = 'URCLINIC';

  // Tabs (B1 `.up-tabs`)
  static const tabHome = 'الرئيسية';
  static const tabAppointments = 'مواعيد';
  static const tabProfile = 'الملف الشخصي';

  // Common
  static const back = 'رجوع';
  static const showPassword = 'إظهار كلمة المرور';
  static const pickDate = 'اختر التاريخ';
  static const male = 'ذكر';
  static const female = 'أنثى';
  static const firstName = 'الاسم الأول';
  static const secondName = 'الاسم الثاني';
  static const lastName = 'اسم العائلة';
  static const email = 'الإيميل';
  static const phone = 'رقم الهاتف';
  static const birthDate = 'تاريخ الميلاد';
  static const gender = 'الجنس';
  static const password = 'كلمة المرور';
}

/// Module A · الدخول وإنشاء الحساب
abstract final class AuthStrings {
  static const brand = 'URCLINIC';
  static const tagline = 'عيادتك بين ايدك';

  // A2
  static const forgotPassword = 'هل نسيت كلمة السر؟';
  static const login = 'تسجيل الدخول';
  static const appleLogin = 'الدخول بـ Apple';
  static const googleLogin = 'الدخول بـ Google';
  static const notMember = 'ليس عضواً؟';
  static const createAccount = 'إنشاء حساب';

  // A3 / A4
  static const agreePrefix = 'أنا أوافق على ';
  static const terms = 'الشروط والأحكام';
  static const and = ' و ';
  static const privacy = 'سياسة الخصوصية';
  static const haveAccount = 'هل لديك حساب؟';
  static const completeTitle = 'أكمل بياناتك';
  static String completeSubtitle(String provider) =>
      'دخلت بحساب $provider. كمّل الخانات الناقصة عشان ينسوى حسابك.';

  // A5
  static const otpTitle = 'رمز التحقق';
  static const otpHeading = 'رمز التحقق لرقم الهاتف';
  static const otpSentTo = 'أرسلنا رمز إلى رقمك المنتهي بـ ';
  static const resendIn = 'إعادة الإرسال بعد ';
  static const confirm = 'تأكيد';

  // A6
  static const enableNotifTitle = 'فعّل الإشعارات';
  static const enableNotifBody = 'عشان توصلك مواعيدك والتذكيرات والعروض';
  static const enableNotif = 'تفعيل الإشعارات';
  static const later = 'لاحقاً';

  // A7
  static const forgotTitle = 'نسيت كلمة السر';
  static const send = 'إرسال';
  static const resetSent = 'توصلك رسالة لتغيير كلمة المرور.';
}

/// Module B · الرئيسية والعروض
abstract final class HomeStrings {
  static String hello(String name) => 'أهلاً، $name';
  static const map = 'الخريطة';
  static const notificationsNew = 'الإشعارات، يوجد جديد';
  static const notifications = 'الإشعارات';
  static const searchHint = 'ابحث عن طبيب، عيادة، أو خدمة';
  static const nextAppointment = 'موعدك الجاي';
  static const ad = 'إعلان';
  static const offers = 'العروض';
  static const seeAll = 'عرض الكل';
  static const mostSearched = 'الأكثر بحثاً';
  static const clinics = 'العيادات';
  static const sortBy = 'ترتيب حسب';
  static const ask = 'اسأل';

  // B2 sort
  static const sortAz = 'من أ إلى ي';
  static const sortZa = 'من ي إلى أ';
  static const sortNearest = 'أقرب العيادات';
  static const sortDiscounts = 'يوجد خصومات';

  // B3 filter
  static const filter = 'فلتر';
  static const clear = 'مسح';
  static const emergency = 'طوارئ ٢٤/٧';
  static const emergencyHint = 'العيادات اللي فيها طوارئ بس';
  static const discounts = 'يوجد خصومات';
  static const insurance = 'يقبل التأمين';
  static const insuranceHint = 'اختار شركة التأمين';
  static const all = 'الكل';
  static String showResults(int n) => 'عرض النتائج (${_ar(n)})';
}

/// Module B · العروض
abstract final class OffersStrings {
  static const title = 'كل العروض';
  static const filterTitle = 'فلتر العروض';
  static const clinic = 'العيادة';
  static const specialties = 'التخصصات';
  static const services = 'الخدمات';
  static const clinicHint = 'اكتب اسم العيادة';
  static const specialtyHint = 'اكتب اسم التخصص';
  static const serviceHint = 'اكتب اسم الخدمة';
  static const sortSoonest = 'ينتهي قريب';
  static const sortHighest = 'الأعلى خصم';
  static const sortLowest = 'الأقل خصم';
  static String sortLabel(String s) => 'ترتيب: $s';
  static String remove(String s) => 'إزالة $s';
}

/// Module D · صفحة العيادة
abstract final class ClinicStrings {
  static const photos = 'صور من داخل العيادة';
  static const logo = 'شعار العيادة';
  static const call = 'اتصال';
  static const address = 'العنوان';
  static const hours = 'الأوقات';
  static const insurance = 'التأمين';
  static const emergency = 'طوارئ ٢٤/٧';
  static const emergencyHint = 'احجز الحين وتوجّه للعيادة';
  static const bookNow = 'احجز الحين';
  static const offers = 'العروض';
  static String seeAllCount(int n) => 'عرض الكل (${_ar(n)})';
  static const departments = 'الأقسام';
  static String services(List<String> s) => 'الخدمات: ${s.join('، ')}';
  static const chooseDoctor = 'اختر الطبيب';
  static String counter(int i, int n) => '${_ar(i)} / ${_ar(n)}';

  // D2 / D3 / D4
  static const hoursTitle = 'أوقات العمل';
  static const closed = 'مغلق';
  static const googleMaps = 'موقع خرائط جوجل';
  static const insurersTitle = 'شركات التأمين المقبولة';
  static String insurerLogo(String n) => 'شعار $n';
  static const coverageNote =
      'التغطية تختلف حسب البوليصة. تأكد من العيادة قبل الموعد.';
}

/// Shared pickers (X2 / X3)
abstract final class PickerStrings {
  static const addReport = 'إضافة تقرير طبي';
  static const addFiles = 'إضافة ملفات طبية';
  static const photos = 'ألبوم الصور';
  static const files = 'الملفات';
  static const camera = 'الكاميرا';
  static const formats = 'PDF أو JPG أو PNG';
  static const removeFile = 'حذف الملف';
  static const permissionTitle = '«URCLINIC» يبي يوصل للكاميرا والصور';
  static const permissionBody = 'عشان ترفع مستنداتك وتقاريرك الطبية.';
  static const deny = 'عدم السماح';
  static const allow = 'سماح';
  static const denied = 'الصلاحية مرفوضة. تقدر تغيرها من إعدادات الجوال.';
}

/// Module E · الحجز العادي
abstract final class BookingStrings {
  // E1 / E2
  static const bookNow = 'احجز الآن';
  static const aboutDoctor = 'عن الطبيب';
  static const doctorDetails = 'تفاصيل الطبيب';
  static const instagram = 'انستقرام';
  static const aboutMe = 'عن نفسي';
  static const specialty = 'التخصص';
  static const qualification = 'مؤهل';
  static const bookAppointmentNow = 'احجز موعد الآن';

  // E3
  static const formTitle = 'استمارة الحجز';
  static const morning = 'صباحاً';
  static const evening = 'مساءً';
  static const booked = 'محجوز';
  static const bookingFor = 'الحجز';
  static const me = 'أنا';
  static const dependant = 'مريض تابع';
  static const addPatient = 'إضافة مريض جديد';
  static const addHistory = 'أضف التاريخ الطبي';
  static String counter(int n, int max) =>
      '${_ar(n)}$_rlm/$_rlm${_ar(max)}';
  static const reportOptional = 'التقرير الطبي (اختياري)';
  static const next = 'التالي';

  // E4 / E5
  static const summaryTitle = 'ملخص الموعد';
  static const date = 'التاريخ';
  static const time = 'الوقت';
  static const department = 'القسم';
  static const doctor = 'الطبيب';
  static const clinic = 'العيادة';
  static const area = 'المنطقة';
  static const patient = 'المريض';
  static const address = 'العنوان';
  static const number = 'رقم الموعد';
  static const confirm = 'تأكيد الحجز';
  static const success = 'تم حجز الموعد بنجاح';
  static String confirmedFor(String name) => '$name، تم تأكيد حجزك';
  static const goToAppointments = 'اذهب إلى المواعيد';
}

String _ar(int n) => n.arDigits;

/// Right-to-left mark, keeps "٠/٢٥٠" in reading order.
final _rlm = String.fromCharCode(0x200F);
