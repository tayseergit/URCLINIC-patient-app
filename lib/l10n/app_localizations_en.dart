// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonAppName => 'URCLINIC';

  @override
  String get commonTabHome => 'الرئيسية';

  @override
  String get commonTabAppointments => 'مواعيد';

  @override
  String get commonTabProfile => 'الملف الشخصي';

  @override
  String get commonBack => 'Back';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonPickDate => 'Choose a date';

  @override
  String get commonMale => 'Male';

  @override
  String get commonFemale => 'Female';

  @override
  String get commonFirstName => 'First name';

  @override
  String get commonSecondName => 'الاسم الثاني';

  @override
  String get commonLastName => 'Family name';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Phone number';

  @override
  String get commonBirthDate => 'Date of birth';

  @override
  String get commonGender => 'Gender';

  @override
  String get commonPassword => 'Password';

  @override
  String get authTagline => 'Your clinic, in your hands';

  @override
  String get authEmail => 'Email';

  @override
  String get authCivilId => 'Civil ID';

  @override
  String get authMiddleName => 'Middle name';

  @override
  String get authEmailRequired => 'Enter your email';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authPasswordRequired => 'Enter your password';

  @override
  String get authCivilIdInvalid => 'Enter a valid 12-digit Civil ID';

  @override
  String get authFieldRequired => 'This field is required';

  @override
  String get authPhoneInvalid => 'Enter a valid phone number';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authTermsRequired => 'You must accept the terms and conditions';

  @override
  String get commonRequiredFields => 'Complete all required fields';

  @override
  String get authLogin => 'Log in';

  @override
  String get authLoggingIn => 'Signing in…';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authCreatingAccount => 'Creating account…';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNotMember => 'Not a member?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authRestoreTitle => 'Restore account';

  @override
  String get authRestoreBody =>
      'This account is pending deletion. Would you like to restore it?';

  @override
  String get authLater => 'Later';

  @override
  String get authAppleLogin => 'Continue with Apple';

  @override
  String get authGoogleLogin => 'Continue with Google';

  @override
  String get authAgreePrefix => 'I agree to the ';

  @override
  String get commonTerms => 'Terms and Conditions';

  @override
  String get authAnd => ' and ';

  @override
  String get commonPrivacy => 'Privacy Policy';

  @override
  String get authOtpTitle => 'Verification code';

  @override
  String get authOtpHeading => 'Enter the verification code';

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authVerify => 'Verify';

  @override
  String get authVerifying => 'Verifying…';

  @override
  String get authSend => 'Send';

  @override
  String get authForgotTitle => 'Forgot password';

  @override
  String get authResetSent => 'We sent you a password reset email.';

  @override
  String get authEnableNotifTitle => 'Enable notifications';

  @override
  String get authEnableNotifBody =>
      'Get appointment reminders and clinic offers.';

  @override
  String get authEnableNotif => 'Enable notifications';

  @override
  String get authRetry => 'Try again';

  @override
  String get authSessionLoading => 'Checking your session…';

  @override
  String get authSessionUnavailable =>
      'Could not check your session. Check your connection.';

  @override
  String authCodeSentSms(String phoneLastTwo) {
    return 'We sent a code by text message to the number ending in $phoneLastTwo';
  }

  @override
  String get authCodeSentEmail => 'We sent a verification code to your email';

  @override
  String authResendCountdown(String time) {
    return 'Resend in $time';
  }

  @override
  String get authSignupAnd => ' and ';

  @override
  String get authSignupHaveAccount => 'Already have an account?';

  @override
  String get errorsNetwork =>
      'Could not reach the server. Check your internet connection';

  @override
  String get errorsInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorsDeletionPending => 'This account is pending deletion';

  @override
  String get errorsSmsUnavailable =>
      'The verification code cannot be sent right now';

  @override
  String get errorsTooManyRequests => 'Too many attempts. Please wait a moment';

  @override
  String get errorsInvalidCode => 'Incorrect code';

  @override
  String get errorsAccountExists =>
      'An account already exists with these details';

  @override
  String get errorsUnknown => 'Something went wrong. Please try again';

  @override
  String get commonOffers => 'Offers';

  @override
  String get homeMostSearched => 'Most searched';

  @override
  String get homeSortBy => 'Sort by';

  @override
  String get homeSortAz => 'A to Z';

  @override
  String get homeNotificationsNew => 'Notifications, new items';

  @override
  String get homeInsuranceHint => 'Choose an insurance company';

  @override
  String get homeNextAppointment => 'Your next appointment';

  @override
  String get homeClinics => 'Clinics';

  @override
  String get homeEmergencyHint => 'Clinics with emergency service only';

  @override
  String get homeSortNearest => 'Nearest clinics';

  @override
  String get homeSortZa => 'Z to A';

  @override
  String get commonSearchHint => 'Search for a doctor, clinic, or service';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get commonDiscounts => 'Discounts available';

  @override
  String homeShowResults(String count) {
    return 'Show results ($count)';
  }

  @override
  String get homeAsk => 'Ask';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonEmergency => '24/7 emergency';

  @override
  String get commonInsurance => 'Accepts insurance';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeAll => 'All';

  @override
  String get commonFilter => 'Filter';

  @override
  String get homeAd => 'Ad';

  @override
  String get homeClear => 'Clear';

  @override
  String get commonMap => 'Map';

  @override
  String get offersTitle => 'كل العروض';

  @override
  String get offersFilterTitle => 'فلتر العروض';

  @override
  String get commonClinic => 'العيادة';

  @override
  String get commonSpecialties => 'التخصصات';

  @override
  String get commonServices => 'الخدمات';

  @override
  String get commonClinicHint => 'اكتب اسم العيادة';

  @override
  String get commonSpecialtyHint => 'اكتب اسم التخصص';

  @override
  String get commonServiceHint => 'اكتب اسم الخدمة';

  @override
  String get offersSortSoonest => 'ينتهي قريب';

  @override
  String get offersSortHighest => 'الأعلى خصم';

  @override
  String get offersSortLowest => 'الأقل خصم';

  @override
  String get clinicPhotos => 'صور من داخل العيادة';

  @override
  String get clinicLogo => 'شعار العيادة';

  @override
  String get clinicCall => 'اتصال';

  @override
  String get commonAddress => 'العنوان';

  @override
  String get clinicHours => 'الأوقات';

  @override
  String get commonInsurance2 => 'التأمين';

  @override
  String get clinicEmergencyHint => 'احجز الحين وتوجّه للعيادة';

  @override
  String get clinicBookNow => 'احجز الحين';

  @override
  String get clinicDepartments => 'الأقسام';

  @override
  String get clinicChooseDoctor => 'اختر الطبيب';

  @override
  String get clinicHoursTitle => 'أوقات العمل';

  @override
  String get clinicClosed => 'مغلق';

  @override
  String get clinicGoogleMaps => 'موقع خرائط جوجل';

  @override
  String get clinicInsurersTitle => 'شركات التأمين المقبولة';

  @override
  String get clinicCoverageNote =>
      'التغطية تختلف حسب البوليصة. تأكد من العيادة قبل الموعد.';

  @override
  String get pickerAddReport => 'إضافة تقرير طبي';

  @override
  String get pickerAddFiles => 'إضافة ملفات طبية';

  @override
  String get pickerPhotos => 'ألبوم الصور';

  @override
  String get pickerFiles => 'الملفات';

  @override
  String get pickerCamera => 'الكاميرا';

  @override
  String get pickerFormats => 'PDF أو JPG أو PNG';

  @override
  String get pickerRemoveFile => 'حذف الملف';

  @override
  String get pickerPermissionTitle => '«URCLINIC» يبي يوصل للكاميرا والصور';

  @override
  String get pickerPermissionBody => 'عشان ترفع مستنداتك وتقاريرك الطبية.';

  @override
  String get pickerDeny => 'عدم السماح';

  @override
  String get pickerAllow => 'سماح';

  @override
  String get pickerDenied => 'الصلاحية مرفوضة. تقدر تغيرها من إعدادات الجوال.';

  @override
  String get bookingBookNow => 'احجز الآن';

  @override
  String get bookingAboutDoctor => 'عن الطبيب';

  @override
  String get bookingDoctorDetails => 'تفاصيل الطبيب';

  @override
  String get bookingInstagram => 'انستقرام';

  @override
  String get bookingAboutMe => 'عن نفسي';

  @override
  String get commonSpecialty => 'التخصص';

  @override
  String get bookingQualification => 'مؤهل';

  @override
  String get bookingBookAppointmentNow => 'احجز موعد الآن';

  @override
  String get bookingFormTitle => 'استمارة الحجز';

  @override
  String get bookingMorning => 'صباحاً';

  @override
  String get bookingEvening => 'مساءً';

  @override
  String get bookingBooked => 'محجوز';

  @override
  String get bookingBookingFor => 'الحجز';

  @override
  String get bookingMe => 'أنا';

  @override
  String get bookingDependant => 'مريض تابع';

  @override
  String get bookingAddPatient => 'إضافة مريض جديد';

  @override
  String get bookingAddHistory => 'أضف التاريخ الطبي';

  @override
  String get bookingReportOptional => 'التقرير الطبي (اختياري)';

  @override
  String get bookingNext => 'التالي';

  @override
  String get bookingSummaryTitle => 'ملخص الموعد';

  @override
  String get bookingDate => 'التاريخ';

  @override
  String get commonTime => 'الوقت';

  @override
  String get bookingDepartment => 'القسم';

  @override
  String get commonDoctor => 'الطبيب';

  @override
  String get bookingArea => 'المنطقة';

  @override
  String get commonPatient => 'المريض';

  @override
  String get commonAppointmentNo => 'رقم الموعد';

  @override
  String get bookingConfirm => 'تأكيد الحجز';

  @override
  String get bookingSuccess => 'تم حجز الموعد بنجاح';

  @override
  String get bookingGoToAppointments => 'اذهب إلى المواعيد';

  @override
  String get emergencySheetTitle => 'حجز طوارئ';

  @override
  String get emergencyBookingFor => 'الحجز لـ';

  @override
  String get emergencyBook => 'حجز';

  @override
  String get emergencySummaryTitle => 'ملخص حجز الطوارئ';

  @override
  String get emergencyType => 'النوع';

  @override
  String get emergencyNow => 'الحين';

  @override
  String get emergencyTitle => 'حجز الطوارئ';

  @override
  String get emergencySuccess => 'تم حجز الطوارئ';

  @override
  String get emergencyNumber => 'رقم الحجز';

  @override
  String get emergencyBookedAt => 'وقت الحجز';

  @override
  String get emergencyClinicName => 'اسم العيادة';

  @override
  String get emergencyStatus => 'الحالة';

  @override
  String get commonGoToClinic => 'توجّه للعيادة';

  @override
  String get emergencyLocation => 'الموقع';

  @override
  String get emergencyCallClinic => 'اتصل بالعيادة';

  @override
  String get searchEmptyTitle => 'اكتب اسم طبيب أو عيادة أو تخصص أو خدمة';

  @override
  String get searchEmptyHint => 'أو اختر من «فلتر»';

  @override
  String get searchDoctor => 'طبيب';

  @override
  String get searchClinic => 'عيادة';

  @override
  String get searchSpecialty => 'تخصص';

  @override
  String get searchService => 'خدمة';

  @override
  String get searchInsuranceHint => 'اكتب اسم شركة التأمين';

  @override
  String get searchFemale => 'طبيبة';

  @override
  String get mapLocateMe => 'حدد موقعي';

  @override
  String get mapYou => 'موقعك';

  @override
  String get commonMyAppointments => 'مواعيدي';

  @override
  String get appointmentsUpcoming => 'القادمة';

  @override
  String get appointmentsCompleted => 'مكتمل';

  @override
  String get appointmentsCancelled => 'تم الإلغاء';

  @override
  String get appointmentsConfirmCancel => 'متأكد تبي تلغي الموعد؟';

  @override
  String get appointmentsCancelAppointment => 'إلغاء الموعد';

  @override
  String get appointmentsCancelledToast => 'تم إلغاء الموعد';

  @override
  String get appointmentsDetails => 'تفاصيل الموعد';

  @override
  String get appointmentsDateTime => 'التاريخ والوقت';

  @override
  String get appointmentsStatus => 'حالة الموعد';

  @override
  String get commonConfirmed => 'مؤكد';

  @override
  String get commonCancelledTag => 'ملغي';

  @override
  String get commonByClinic => 'ألغته العيادة';

  @override
  String get commonByYou => 'ألغيته أنت';

  @override
  String get commonByDeletion => 'انلغى بسبب حذف الحساب';

  @override
  String get notificationsReadAll => 'اقرأ الكل';

  @override
  String get profileEditProfile => 'تعديل الملف الشخصي';

  @override
  String get profileMedical => 'الملف الطبي';

  @override
  String get profileOtherPatient => 'مريض آخر';

  @override
  String get profileMyAppointmentsHint => 'شوف تفاصيل مواعيدك';

  @override
  String get profileNotifications => 'إشعارات';

  @override
  String get commonSettings => 'الإعدادات';

  @override
  String get commonAbout => 'حول التطبيق';

  @override
  String get commonContactUs => 'تواصل معنا';

  @override
  String get profileLogout => 'تسجيل خروج';

  @override
  String get profileUpdate => 'تحديث';

  @override
  String get profileMedicalNote =>
      'ملفك الطبي يظهر بس للعيادة اللي تحجز عندها.';

  @override
  String get profileYes => 'نعم';

  @override
  String get profileNo => 'لا';

  @override
  String get profileDocuments => 'المستندات الطبية (اختياري)';

  @override
  String get profileManagePatients => 'إدارة المريض';

  @override
  String get profileAddPatient => 'إضافة مريض';

  @override
  String get profilePatientData => 'بيانات المريض';

  @override
  String get profileRelation => 'العلاقة';

  @override
  String get profileChoose => 'اختر';

  @override
  String get profileContact => 'بيانات التواصل (اختياري)';

  @override
  String get profileMedicalFiles => 'الملفات الطبية (اختياري)';

  @override
  String get profileSave => 'حفظ';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsArabic => 'العربية';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsNewPassword => 'كلمة المرور الجديدة';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteBody =>
      'حسابك بينحذف نهائياً بعد ٣٠ يوم، وتقدر تسترجعه خلالها. مواعيدك القادمة بتنلغي.';

  @override
  String get settingsConfirmDelete => 'تأكيد طلب الحذف';

  @override
  String get settingsDeletingBody =>
      'طلبت حذف حسابك. خلال ٣٠ يوم من الطلب تقدر ترجعه، بس المواعيد الملغية ما ترجع. بعدها الحذف نهائي، وما تقدر تسترجع أي شي.';

  @override
  String get settingsRestore => 'استرجاع الحساب';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsCancellation => 'سياسة الإلغاء';

  @override
  String get settingsDataDeletion => 'طلب حذف البيانات';

  @override
  String get settingsAboutUs => 'من نحن';

  @override
  String get widgetKuwaitCode => '+٩٦٥';

  @override
  String get widgetSearch => 'بحث';

  @override
  String get widgetClose => 'إغلاق';

  @override
  String get widgetEmergency => 'طوارئ';

  @override
  String get widgetAttended => 'تم الحضور';

  @override
  String get widgetNoShow => 'لم يتم الحضور';

  @override
  String get widgetArrived => 'وصل';

  @override
  String get widgetNotArrived => 'ما وصل';

  @override
  String get widgetCancel => 'إلغاء';

  @override
  String get widgetDiscount => 'خصم';

  @override
  String offersSortLabel(String sort) {
    return 'ترتيب: $sort';
  }

  @override
  String commonRemove(String label) {
    return 'إزالة $label';
  }

  @override
  String clinicSeeAllCount(String count) {
    return 'عرض الكل ($count)';
  }

  @override
  String clinicServicesList(String services) {
    return 'الخدمات: $services';
  }

  @override
  String clinicInsurerLogo(String name) {
    return 'شعار $name';
  }

  @override
  String bookingConfirmedFor(String name) {
    return '$name، تم تأكيد حجزك';
  }

  @override
  String emergencyGoNowTo(String clinic) {
    return 'توجّه الحين لـ $clinic';
  }

  @override
  String commonApptHash(String number) {
    return 'موعد #$number';
  }

  @override
  String settingsDeletingIn(String days) {
    return 'حسابك بينحذف بعد $days يوم';
  }

  @override
  String widgetFilterCount(String count) {
    return 'فلتر ($count)';
  }

  @override
  String widgetBookingLabel(String number) {
    return 'حجز #$number';
  }

  @override
  String widgetPatientLine(String name) {
    return 'المريض: $name';
  }

  @override
  String widgetReasonLine(String reason) {
    return 'السبب: $reason';
  }

  @override
  String widgetUntil(String date) {
    return 'لين $date';
  }

  @override
  String widgetRange(String from, String to) {
    return 'من $from إلى $to · للحجز من التطبيق';
  }

  @override
  String widgetPercent(String number) {
    return '$number٪';
  }

  @override
  String profileUnread(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
    );
    return '$_temp0';
  }

  @override
  String get appointmentsRetry => 'إعادة المحاولة';
}
