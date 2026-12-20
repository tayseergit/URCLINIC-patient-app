import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @commonAppName.
  ///
  /// In ar, this message translates to:
  /// **'URCLINIC'**
  String get commonAppName;

  /// No description provided for @commonTabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get commonTabHome;

  /// No description provided for @commonTabAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد'**
  String get commonTabAppointments;

  /// No description provided for @commonTabProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get commonTabProfile;

  /// No description provided for @commonBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get commonBack;

  /// No description provided for @commonShowPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get commonShowPassword;

  /// No description provided for @commonPickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get commonPickDate;

  /// No description provided for @commonMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get commonMale;

  /// No description provided for @commonFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get commonFemale;

  /// No description provided for @commonFirstName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأول'**
  String get commonFirstName;

  /// No description provided for @commonSecondName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الثاني'**
  String get commonSecondName;

  /// No description provided for @commonLastName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العائلة'**
  String get commonLastName;

  /// No description provided for @commonEmail.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل'**
  String get commonEmail;

  /// No description provided for @commonPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get commonPhone;

  /// No description provided for @commonBirthDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get commonBirthDate;

  /// No description provided for @commonGender.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get commonGender;

  /// No description provided for @commonPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get commonPassword;

  /// No description provided for @authTagline.
  ///
  /// In ar, this message translates to:
  /// **'عيادتك بين يديك'**
  String get authTagline;

  /// No description provided for @authEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmail;

  /// No description provided for @authCivilId.
  ///
  /// In ar, this message translates to:
  /// **'الرقم المدني'**
  String get authCivilId;

  /// No description provided for @authMiddleName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأوسط'**
  String get authMiddleName;

  /// No description provided for @authEmailRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال البريد الإلكتروني'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال بريد إلكتروني صحيح'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال كلمة المرور'**
  String get authPasswordRequired;

  /// No description provided for @authCivilIdInvalid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم مدني صحيح من ١٢ رقمًا'**
  String get authCivilIdInvalid;

  /// No description provided for @authFieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get authFieldRequired;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم هاتف صحيح'**
  String get authPhoneInvalid;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور يجب ألا تقل عن ٨ أحرف'**
  String get authPasswordTooShort;

  /// No description provided for @authTermsRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب الموافقة على الشروط والأحكام'**
  String get authTermsRequired;

  /// No description provided for @commonRequiredFields.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إكمال جميع الحقول المطلوبة'**
  String get commonRequiredFields;

  /// No description provided for @authLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get authLogin;

  /// No description provided for @authLoggingIn.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الدخول…'**
  String get authLoggingIn;

  /// No description provided for @authCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authCreateAccount;

  /// No description provided for @authCreatingAccount.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إنشاء الحساب…'**
  String get authCreatingAccount;

  /// No description provided for @authForgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'هل نسيت كلمة المرور؟'**
  String get authForgotPassword;

  /// No description provided for @authNotMember.
  ///
  /// In ar, this message translates to:
  /// **'لست عضوًا؟'**
  String get authNotMember;

  /// No description provided for @authHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟'**
  String get authHaveAccount;

  /// No description provided for @authRestoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الحساب'**
  String get authRestoreTitle;

  /// No description provided for @authRestoreBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب بانتظار الحذف. هل تريد استعادته؟'**
  String get authRestoreBody;

  /// No description provided for @authLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get authLater;

  /// No description provided for @authAppleLogin.
  ///
  /// In ar, this message translates to:
  /// **'الدخول عبر Apple'**
  String get authAppleLogin;

  /// No description provided for @authGoogleLogin.
  ///
  /// In ar, this message translates to:
  /// **'الدخول عبر Google'**
  String get authGoogleLogin;

  /// No description provided for @authAgreePrefix.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على '**
  String get authAgreePrefix;

  /// No description provided for @commonTerms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get commonTerms;

  /// No description provided for @authAnd.
  ///
  /// In ar, this message translates to:
  /// **' و '**
  String get authAnd;

  /// No description provided for @commonPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get commonPrivacy;

  /// No description provided for @authOtpTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get authOtpTitle;

  /// No description provided for @authOtpHeading.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get authOtpHeading;

  /// No description provided for @authResendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get authResendCode;

  /// No description provided for @authVerify.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get authVerify;

  /// No description provided for @authVerifying.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق…'**
  String get authVerifying;

  /// No description provided for @authSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get authSend;

  /// No description provided for @authForgotTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور'**
  String get authForgotTitle;

  /// No description provided for @authResetSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالة إعادة تعيين كلمة المرور.'**
  String get authResetSent;

  /// No description provided for @authEnableNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات'**
  String get authEnableNotifTitle;

  /// No description provided for @authEnableNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'لتصلك مواعيدك والتذكيرات والعروض.'**
  String get authEnableNotifBody;

  /// No description provided for @authEnableNotif.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الإشعارات'**
  String get authEnableNotif;

  /// No description provided for @authRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get authRetry;

  /// No description provided for @authSessionLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من جلستك…'**
  String get authSessionLoading;

  /// No description provided for @authSessionUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من الجلسة. تحقق من اتصالك بالإنترنت.'**
  String get authSessionUnavailable;

  /// No description provided for @authCodeSentSms.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزًا برسالة نصية إلى الرقم المنتهي بـ {phoneLastTwo}'**
  String authCodeSentSms(String phoneLastTwo);

  /// No description provided for @authCodeSentEmail.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمز التحقق إلى بريدك الإلكتروني'**
  String get authCodeSentEmail;

  /// No description provided for @authResendCountdown.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {time}'**
  String authResendCountdown(String time);

  /// No description provided for @authSignupAnd.
  ///
  /// In ar, this message translates to:
  /// **' و'**
  String get authSignupAnd;

  /// No description provided for @authSignupHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get authSignupHaveAccount;

  /// No description provided for @errorsNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم، تحقق من الإنترنت'**
  String get errorsNetwork;

  /// No description provided for @errorsInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة'**
  String get errorsInvalidCredentials;

  /// No description provided for @errorsDeletionPending.
  ///
  /// In ar, this message translates to:
  /// **'الحساب بانتظار الحذف'**
  String get errorsDeletionPending;

  /// No description provided for @errorsSmsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رمز التحقق حالياً'**
  String get errorsSmsUnavailable;

  /// No description provided for @errorsTooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة، انتظر قليلاً'**
  String get errorsTooManyRequests;

  /// No description provided for @errorsInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح'**
  String get errorsInvalidCode;

  /// No description provided for @errorsAccountExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مسجّل مسبقًا'**
  String get errorsAccountExists;

  /// No description provided for @errorsSmsCooldown.
  ///
  /// In ar, this message translates to:
  /// **'انتظر قليلاً قبل طلب رمز جديد'**
  String get errorsSmsCooldown;

  /// No description provided for @errorsEmergencyUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الطوارئ غير متاحة الحين'**
  String get errorsEmergencyUnavailable;

  /// No description provided for @authEmailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد الإلكتروني مسجّل مسبقًا'**
  String get authEmailTaken;

  /// No description provided for @authPhoneTaken.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف هذا مسجّل مسبقًا'**
  String get authPhoneTaken;

  /// No description provided for @authCivilIdTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم المدني مسجّل مسبقًا'**
  String get authCivilIdTaken;

  /// No description provided for @errorsUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، حاول مجدداً'**
  String get errorsUnknown;

  /// No description provided for @commonOffers.
  ///
  /// In ar, this message translates to:
  /// **'العروض'**
  String get commonOffers;

  /// No description provided for @homeMostSearched.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر بحثاً'**
  String get homeMostSearched;

  /// No description provided for @homeSortBy.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب حسب'**
  String get homeSortBy;

  /// No description provided for @homeInsuranceHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار شركة التأمين'**
  String get homeInsuranceHint;

  /// No description provided for @homeAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get homeAll;

  /// No description provided for @homeSortAz.
  ///
  /// In ar, this message translates to:
  /// **'من أ إلى ي'**
  String get homeSortAz;

  /// No description provided for @homeNotificationsNew.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات، يوجد جديد'**
  String get homeNotificationsNew;

  /// No description provided for @homeNextAppointment.
  ///
  /// In ar, this message translates to:
  /// **'موعدك الجاي'**
  String get homeNextAppointment;

  /// No description provided for @homeClinics.
  ///
  /// In ar, this message translates to:
  /// **'العيادات'**
  String get homeClinics;

  /// No description provided for @homeEmergencyHint.
  ///
  /// In ar, this message translates to:
  /// **'العيادات اللي فيها طوارئ بس'**
  String get homeEmergencyHint;

  /// No description provided for @homeSortZa.
  ///
  /// In ar, this message translates to:
  /// **'من ي إلى أ'**
  String get homeSortZa;

  /// No description provided for @commonSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن طبيب، عيادة، أو خدمة'**
  String get commonSearchHint;

  /// No description provided for @homeHello.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String homeHello(String name);

  /// No description provided for @commonDiscounts.
  ///
  /// In ar, this message translates to:
  /// **'يوجد خصومات'**
  String get commonDiscounts;

  /// No description provided for @homeShowResults.
  ///
  /// In ar, this message translates to:
  /// **'عرض النتائج ({count})'**
  String homeShowResults(String count);

  /// No description provided for @homeAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسأل'**
  String get homeAsk;

  /// No description provided for @commonNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get commonNotifications;

  /// No description provided for @commonEmergency.
  ///
  /// In ar, this message translates to:
  /// **'طوارئ ٢٤/٧'**
  String get commonEmergency;

  /// No description provided for @commonInsurance.
  ///
  /// In ar, this message translates to:
  /// **'يقبل التأمين'**
  String get commonInsurance;

  /// No description provided for @homeSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get homeSeeAll;

  /// No description provided for @commonFilter.
  ///
  /// In ar, this message translates to:
  /// **'فلتر'**
  String get commonFilter;

  /// No description provided for @homeAd.
  ///
  /// In ar, this message translates to:
  /// **'إعلان'**
  String get homeAd;

  /// No description provided for @homeClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get homeClear;

  /// No description provided for @commonMap.
  ///
  /// In ar, this message translates to:
  /// **'الخريطة'**
  String get commonMap;

  /// No description provided for @offersTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل العروض'**
  String get offersTitle;

  /// No description provided for @offersFilterTitle.
  ///
  /// In ar, this message translates to:
  /// **'فلتر العروض'**
  String get offersFilterTitle;

  /// No description provided for @commonClinic.
  ///
  /// In ar, this message translates to:
  /// **'العيادة'**
  String get commonClinic;

  /// No description provided for @commonSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات'**
  String get commonSpecialties;

  /// No description provided for @commonServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get commonServices;

  /// No description provided for @commonClinicHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم العيادة'**
  String get commonClinicHint;

  /// No description provided for @commonSpecialtyHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم التخصص'**
  String get commonSpecialtyHint;

  /// No description provided for @commonServiceHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الخدمة'**
  String get commonServiceHint;

  /// No description provided for @offersSortSoonest.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي قريب'**
  String get offersSortSoonest;

  /// No description provided for @offersSortHighest.
  ///
  /// In ar, this message translates to:
  /// **'الأعلى خصم'**
  String get offersSortHighest;

  /// No description provided for @offersSortLowest.
  ///
  /// In ar, this message translates to:
  /// **'الأقل خصم'**
  String get offersSortLowest;

  /// No description provided for @clinicPhotos.
  ///
  /// In ar, this message translates to:
  /// **'صور من داخل العيادة'**
  String get clinicPhotos;

  /// No description provided for @clinicLogo.
  ///
  /// In ar, this message translates to:
  /// **'شعار العيادة'**
  String get clinicLogo;

  /// No description provided for @clinicCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get clinicCall;

  /// No description provided for @commonAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get commonAddress;

  /// No description provided for @clinicHours.
  ///
  /// In ar, this message translates to:
  /// **'الأوقات'**
  String get clinicHours;

  /// No description provided for @commonInsurance2.
  ///
  /// In ar, this message translates to:
  /// **'التأمين'**
  String get commonInsurance2;

  /// No description provided for @clinicEmergencyHint.
  ///
  /// In ar, this message translates to:
  /// **'احجز الحين وتوجّه للعيادة'**
  String get clinicEmergencyHint;

  /// No description provided for @clinicBookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز الحين'**
  String get clinicBookNow;

  /// No description provided for @clinicDepartments.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get clinicDepartments;

  /// No description provided for @clinicChooseDoctor.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطبيب'**
  String get clinicChooseDoctor;

  /// No description provided for @clinicHoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'أوقات العمل'**
  String get clinicHoursTitle;

  /// No description provided for @clinicClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get clinicClosed;

  /// No description provided for @clinicGoogleMaps.
  ///
  /// In ar, this message translates to:
  /// **'موقع خرائط جوجل'**
  String get clinicGoogleMaps;

  /// No description provided for @clinicInsurersTitle.
  ///
  /// In ar, this message translates to:
  /// **'شركات التأمين المقبولة'**
  String get clinicInsurersTitle;

  /// No description provided for @clinicCoverageNote.
  ///
  /// In ar, this message translates to:
  /// **'التغطية تختلف حسب البوليصة. تأكد من العيادة قبل الموعد.'**
  String get clinicCoverageNote;

  /// No description provided for @pickerAddReport.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تقرير طبي'**
  String get pickerAddReport;

  /// No description provided for @pickerAddFiles.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ملفات طبية'**
  String get pickerAddFiles;

  /// No description provided for @pickerPhotos.
  ///
  /// In ar, this message translates to:
  /// **'ألبوم الصور'**
  String get pickerPhotos;

  /// No description provided for @pickerFiles.
  ///
  /// In ar, this message translates to:
  /// **'الملفات'**
  String get pickerFiles;

  /// No description provided for @pickerCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get pickerCamera;

  /// No description provided for @pickerFormats.
  ///
  /// In ar, this message translates to:
  /// **'PDF أو JPG أو PNG'**
  String get pickerFormats;

  /// No description provided for @pickerRemoveFile.
  ///
  /// In ar, this message translates to:
  /// **'حذف الملف'**
  String get pickerRemoveFile;

  /// No description provided for @pickerPermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'«URCLINIC» يبي يوصل للكاميرا والصور'**
  String get pickerPermissionTitle;

  /// No description provided for @pickerPermissionBody.
  ///
  /// In ar, this message translates to:
  /// **'عشان ترفع مستنداتك وتقاريرك الطبية.'**
  String get pickerPermissionBody;

  /// No description provided for @pickerDeny.
  ///
  /// In ar, this message translates to:
  /// **'عدم السماح'**
  String get pickerDeny;

  /// No description provided for @pickerAllow.
  ///
  /// In ar, this message translates to:
  /// **'سماح'**
  String get pickerAllow;

  /// No description provided for @pickerDenied.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحية مرفوضة. تقدر تغيرها من إعدادات الجوال.'**
  String get pickerDenied;

  /// No description provided for @bookingBookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز الآن'**
  String get bookingBookNow;

  /// No description provided for @bookingAboutDoctor.
  ///
  /// In ar, this message translates to:
  /// **'عن الطبيب'**
  String get bookingAboutDoctor;

  /// No description provided for @bookingDoctorDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطبيب'**
  String get bookingDoctorDetails;

  /// No description provided for @bookingInstagram.
  ///
  /// In ar, this message translates to:
  /// **'انستقرام'**
  String get bookingInstagram;

  /// No description provided for @bookingAboutMe.
  ///
  /// In ar, this message translates to:
  /// **'عن نفسي'**
  String get bookingAboutMe;

  /// No description provided for @commonSpecialty.
  ///
  /// In ar, this message translates to:
  /// **'التخصص'**
  String get commonSpecialty;

  /// No description provided for @bookingQualification.
  ///
  /// In ar, this message translates to:
  /// **'مؤهل'**
  String get bookingQualification;

  /// No description provided for @bookingBookAppointmentNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعد الآن'**
  String get bookingBookAppointmentNow;

  /// No description provided for @bookingFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'استمارة الحجز'**
  String get bookingFormTitle;

  /// No description provided for @bookingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباحاً'**
  String get bookingMorning;

  /// No description provided for @bookingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساءً'**
  String get bookingEvening;

  /// No description provided for @bookingBooked.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get bookingBooked;

  /// No description provided for @bookingBookingFor.
  ///
  /// In ar, this message translates to:
  /// **'الحجز'**
  String get bookingBookingFor;

  /// No description provided for @bookingMe.
  ///
  /// In ar, this message translates to:
  /// **'أنا'**
  String get bookingMe;

  /// No description provided for @bookingDependant.
  ///
  /// In ar, this message translates to:
  /// **'مريض تابع'**
  String get bookingDependant;

  /// No description provided for @bookingAddPatient.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مريض جديد'**
  String get bookingAddPatient;

  /// No description provided for @bookingAddHistory.
  ///
  /// In ar, this message translates to:
  /// **'أضف التاريخ الطبي'**
  String get bookingAddHistory;

  /// No description provided for @bookingReportOptional.
  ///
  /// In ar, this message translates to:
  /// **'التقرير الطبي (اختياري)'**
  String get bookingReportOptional;

  /// No description provided for @bookingNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get bookingNext;

  /// No description provided for @bookingSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الموعد'**
  String get bookingSummaryTitle;

  /// No description provided for @bookingDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get bookingDate;

  /// No description provided for @commonTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get commonTime;

  /// No description provided for @bookingDepartment.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get bookingDepartment;

  /// No description provided for @commonDoctor.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب'**
  String get commonDoctor;

  /// No description provided for @bookingArea.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة'**
  String get bookingArea;

  /// No description provided for @commonPatient.
  ///
  /// In ar, this message translates to:
  /// **'المريض'**
  String get commonPatient;

  /// No description provided for @commonAppointmentNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموعد'**
  String get commonAppointmentNo;

  /// No description provided for @bookingConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get bookingConfirm;

  /// No description provided for @bookingSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز الموعد بنجاح'**
  String get bookingSuccess;

  /// No description provided for @bookingGoToAppointments.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى المواعيد'**
  String get bookingGoToAppointments;

  /// No description provided for @emergencySheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجز طوارئ'**
  String get emergencySheetTitle;

  /// No description provided for @emergencyBookingFor.
  ///
  /// In ar, this message translates to:
  /// **'الحجز لـ'**
  String get emergencyBookingFor;

  /// No description provided for @emergencyBook.
  ///
  /// In ar, this message translates to:
  /// **'حجز'**
  String get emergencyBook;

  /// No description provided for @emergencySummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص حجز الطوارئ'**
  String get emergencySummaryTitle;

  /// No description provided for @emergencyType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get emergencyType;

  /// No description provided for @emergencyNow.
  ///
  /// In ar, this message translates to:
  /// **'الحين'**
  String get emergencyNow;

  /// No description provided for @emergencyTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجز الطوارئ'**
  String get emergencyTitle;

  /// No description provided for @emergencySuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز الطوارئ'**
  String get emergencySuccess;

  /// No description provided for @emergencyNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحجز'**
  String get emergencyNumber;

  /// No description provided for @emergencyBookedAt.
  ///
  /// In ar, this message translates to:
  /// **'وقت الحجز'**
  String get emergencyBookedAt;

  /// No description provided for @emergencyClinicName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العيادة'**
  String get emergencyClinicName;

  /// No description provided for @emergencyStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get emergencyStatus;

  /// No description provided for @commonGoToClinic.
  ///
  /// In ar, this message translates to:
  /// **'توجّه للعيادة'**
  String get commonGoToClinic;

  /// No description provided for @emergencyLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get emergencyLocation;

  /// No description provided for @emergencyCallClinic.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالعيادة'**
  String get emergencyCallClinic;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم طبيب أو عيادة أو تخصص أو خدمة'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'أو اختر من «فلتر»'**
  String get searchEmptyHint;

  /// No description provided for @searchDoctor.
  ///
  /// In ar, this message translates to:
  /// **'طبيب'**
  String get searchDoctor;

  /// No description provided for @searchClinic.
  ///
  /// In ar, this message translates to:
  /// **'عيادة'**
  String get searchClinic;

  /// No description provided for @searchSpecialty.
  ///
  /// In ar, this message translates to:
  /// **'تخصص'**
  String get searchSpecialty;

  /// No description provided for @searchService.
  ///
  /// In ar, this message translates to:
  /// **'خدمة'**
  String get searchService;

  /// No description provided for @searchInsuranceHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم شركة التأمين'**
  String get searchInsuranceHint;

  /// No description provided for @searchSpecialtyLine.
  ///
  /// In ar, this message translates to:
  /// **'التخصص: {name}'**
  String searchSpecialtyLine(String name);

  /// No description provided for @searchFemale.
  ///
  /// In ar, this message translates to:
  /// **'طبيبة'**
  String get searchFemale;

  /// No description provided for @mapLocateMe.
  ///
  /// In ar, this message translates to:
  /// **'حدد موقعي'**
  String get mapLocateMe;

  /// No description provided for @mapYou.
  ///
  /// In ar, this message translates to:
  /// **'موقعك'**
  String get mapYou;

  /// No description provided for @commonMyAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيدي'**
  String get commonMyAppointments;

  /// No description provided for @appointmentsUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get appointmentsUpcoming;

  /// No description provided for @appointmentsCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get appointmentsCompleted;

  /// No description provided for @appointmentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في مواعيد'**
  String get appointmentsEmpty;

  /// No description provided for @appointmentsCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم الإلغاء'**
  String get appointmentsCancelled;

  /// No description provided for @appointmentsConfirmCancel.
  ///
  /// In ar, this message translates to:
  /// **'متأكد تبي تلغي الموعد؟'**
  String get appointmentsConfirmCancel;

  /// No description provided for @appointmentsCancelAppointment.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد'**
  String get appointmentsCancelAppointment;

  /// No description provided for @appointmentsCancelledToast.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الموعد'**
  String get appointmentsCancelledToast;

  /// No description provided for @appointmentsDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الموعد'**
  String get appointmentsDetails;

  /// No description provided for @appointmentsDateTime.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ والوقت'**
  String get appointmentsDateTime;

  /// No description provided for @appointmentsStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الموعد'**
  String get appointmentsStatus;

  /// No description provided for @commonConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get commonConfirmed;

  /// No description provided for @commonCancelledTag.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get commonCancelledTag;

  /// No description provided for @commonByClinic.
  ///
  /// In ar, this message translates to:
  /// **'ألغته العيادة'**
  String get commonByClinic;

  /// No description provided for @commonByYou.
  ///
  /// In ar, this message translates to:
  /// **'ألغيته أنت'**
  String get commonByYou;

  /// No description provided for @commonByDeletion.
  ///
  /// In ar, this message translates to:
  /// **'انلغى بسبب حذف الحساب'**
  String get commonByDeletion;

  /// No description provided for @notificationsReadAll.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الكل'**
  String get notificationsReadAll;

  /// No description provided for @profileEditProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get profileEditProfile;

  /// No description provided for @profileMedical.
  ///
  /// In ar, this message translates to:
  /// **'الملف الطبي'**
  String get profileMedical;

  /// No description provided for @profileOtherPatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض آخر'**
  String get profileOtherPatient;

  /// No description provided for @profileMyAppointmentsHint.
  ///
  /// In ar, this message translates to:
  /// **'شوف تفاصيل مواعيدك'**
  String get profileMyAppointmentsHint;

  /// No description provided for @profileNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات'**
  String get profileNotifications;

  /// No description provided for @commonSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get commonSettings;

  /// No description provided for @commonAbout.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get commonAbout;

  /// No description provided for @commonContactUs.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get commonContactUs;

  /// No description provided for @profileLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل خروج'**
  String get profileLogout;

  /// No description provided for @profileUpdate.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get profileUpdate;

  /// No description provided for @profileMedicalNote.
  ///
  /// In ar, this message translates to:
  /// **'ملفك الطبي يظهر بس للعيادة اللي تحجز عندها.'**
  String get profileMedicalNote;

  /// No description provided for @profileYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get profileYes;

  /// No description provided for @profileNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get profileNo;

  /// No description provided for @profileDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المستندات الطبية (اختياري)'**
  String get profileDocuments;

  /// No description provided for @profileManagePatients.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المريض'**
  String get profileManagePatients;

  /// No description provided for @profileAddPatient.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مريض'**
  String get profileAddPatient;

  /// No description provided for @profilePatientData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المريض'**
  String get profilePatientData;

  /// No description provided for @profileRelation.
  ///
  /// In ar, this message translates to:
  /// **'العلاقة'**
  String get profileRelation;

  /// No description provided for @profileChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get profileChoose;

  /// No description provided for @profileContact.
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل (اختياري)'**
  String get profileContact;

  /// No description provided for @profileMedicalFiles.
  ///
  /// In ar, this message translates to:
  /// **'الملفات الطبية (اختياري)'**
  String get profileMedicalFiles;

  /// No description provided for @profileSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get profileSave;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @settingsArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsArabic;

  /// No description provided for @settingsEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsEnglish;

  /// No description provided for @settingsChangePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get settingsChangePassword;

  /// No description provided for @settingsNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get settingsNewPassword;

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsWrongCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية غير صحيحة'**
  String get settingsWrongCurrentPassword;

  /// No description provided for @settingsPasswordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور'**
  String get settingsPasswordChanged;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'حسابك بينحذف نهائياً بعد ٣٠ يوم، وتقدر تسترجعه خلالها. مواعيدك القادمة بتنلغي.'**
  String get settingsDeleteBody;

  /// No description provided for @settingsConfirmDelete.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد طلب الحذف'**
  String get settingsConfirmDelete;

  /// No description provided for @settingsDeletingBody.
  ///
  /// In ar, this message translates to:
  /// **'طلبت حذف حسابك. خلال ٣٠ يوم من الطلب تقدر ترجعه، بس المواعيد الملغية ما ترجع. بعدها الحذف نهائي، وما تقدر تسترجع أي شي.'**
  String get settingsDeletingBody;

  /// No description provided for @settingsRestore.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع الحساب'**
  String get settingsRestore;

  /// No description provided for @settingsLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get settingsLogout;

  /// No description provided for @settingsHelp.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get settingsHelp;

  /// No description provided for @settingsCancellation.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الإلغاء'**
  String get settingsCancellation;

  /// No description provided for @settingsDataDeletion.
  ///
  /// In ar, this message translates to:
  /// **'طلب حذف البيانات'**
  String get settingsDataDeletion;

  /// No description provided for @settingsAboutUs.
  ///
  /// In ar, this message translates to:
  /// **'من نحن'**
  String get settingsAboutUs;

  /// No description provided for @widgetKuwaitCode.
  ///
  /// In ar, this message translates to:
  /// **'+٩٦٥'**
  String get widgetKuwaitCode;

  /// No description provided for @widgetSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get widgetSearch;

  /// No description provided for @widgetClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get widgetClose;

  /// No description provided for @widgetEmergency.
  ///
  /// In ar, this message translates to:
  /// **'طوارئ'**
  String get widgetEmergency;

  /// No description provided for @widgetAttended.
  ///
  /// In ar, this message translates to:
  /// **'تم الحضور'**
  String get widgetAttended;

  /// No description provided for @widgetNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم الحضور'**
  String get widgetNoShow;

  /// No description provided for @widgetArrived.
  ///
  /// In ar, this message translates to:
  /// **'وصل'**
  String get widgetArrived;

  /// No description provided for @widgetNotArrived.
  ///
  /// In ar, this message translates to:
  /// **'ما وصل'**
  String get widgetNotArrived;

  /// No description provided for @widgetCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get widgetCancel;

  /// No description provided for @widgetDiscount.
  ///
  /// In ar, this message translates to:
  /// **'خصم'**
  String get widgetDiscount;

  /// No description provided for @offersSortLabel.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب: {sort}'**
  String offersSortLabel(String sort);

  /// No description provided for @commonRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {label}'**
  String commonRemove(String label);

  /// No description provided for @clinicSeeAllCount.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل ({count})'**
  String clinicSeeAllCount(String count);

  /// No description provided for @clinicServicesList.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات: {services}'**
  String clinicServicesList(String services);

  /// No description provided for @clinicInsurerLogo.
  ///
  /// In ar, this message translates to:
  /// **'شعار {name}'**
  String clinicInsurerLogo(String name);

  /// No description provided for @bookingConfirmedFor.
  ///
  /// In ar, this message translates to:
  /// **'{name}، تم تأكيد حجزك'**
  String bookingConfirmedFor(String name);

  /// No description provided for @emergencyGoNowTo.
  ///
  /// In ar, this message translates to:
  /// **'توجّه الحين لـ {clinic}'**
  String emergencyGoNowTo(String clinic);

  /// No description provided for @commonApptHash.
  ///
  /// In ar, this message translates to:
  /// **'موعد #{number}'**
  String commonApptHash(String number);

  /// No description provided for @settingsDeletingIn.
  ///
  /// In ar, this message translates to:
  /// **'حسابك بينحذف بعد {days} يوم'**
  String settingsDeletingIn(String days);

  /// No description provided for @widgetFilterCount.
  ///
  /// In ar, this message translates to:
  /// **'فلتر ({count})'**
  String widgetFilterCount(String count);

  /// No description provided for @widgetBookingLabel.
  ///
  /// In ar, this message translates to:
  /// **'حجز #{number}'**
  String widgetBookingLabel(String number);

  /// No description provided for @widgetHolderLine.
  ///
  /// In ar, this message translates to:
  /// **'صاحب الحساب: {name}'**
  String widgetHolderLine(String name);

  /// No description provided for @widgetPatientLine.
  ///
  /// In ar, this message translates to:
  /// **'المريض: {name}'**
  String widgetPatientLine(String name);

  /// No description provided for @widgetReasonLine.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String widgetReasonLine(String reason);

  /// No description provided for @widgetUntil.
  ///
  /// In ar, this message translates to:
  /// **'لين {date}'**
  String widgetUntil(String date);

  /// No description provided for @widgetRange.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to} · للحجز من التطبيق'**
  String widgetRange(String from, String to);

  /// No description provided for @widgetPercent.
  ///
  /// In ar, this message translates to:
  /// **'{number}٪'**
  String widgetPercent(String number);

  /// No description provided for @profileUnread.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =2{إشعاران غير مقروءين} other{{countText} إشعارات غير مقروءة}}'**
  String profileUnread(int count, String countText);

  /// No description provided for @appointmentsRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get appointmentsRetry;

  /// No description provided for @errorViewOffline.
  ///
  /// In ar, this message translates to:
  /// **'ما في اتصال بالإنترنت'**
  String get errorViewOffline;

  /// No description provided for @errorViewUnknown.
  ///
  /// In ar, this message translates to:
  /// **'صار خطأ، حاول مرة ثانية'**
  String get errorViewUnknown;

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get commonRetry;

  /// No description provided for @relationParent.
  ///
  /// In ar, this message translates to:
  /// **'أب أو أم'**
  String get relationParent;

  /// No description provided for @relationSibling.
  ///
  /// In ar, this message translates to:
  /// **'أخ أو أخت'**
  String get relationSibling;

  /// No description provided for @relationChild.
  ///
  /// In ar, this message translates to:
  /// **'ابن أو ابنة'**
  String get relationChild;

  /// No description provided for @relationOther.
  ///
  /// In ar, this message translates to:
  /// **'قريب آخر'**
  String get relationOther;

  /// No description provided for @bookingLeaveLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجازة'**
  String get bookingLeaveLabel;

  /// No description provided for @bookingNoTimesDay.
  ///
  /// In ar, this message translates to:
  /// **'ما في أوقات بهاليوم'**
  String get bookingNoTimesDay;

  /// No description provided for @bookingNoTimesPeriod.
  ///
  /// In ar, this message translates to:
  /// **'ما في أوقات بهالفترة'**
  String get bookingNoTimesPeriod;

  /// No description provided for @bookingDoctorOnLeave.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب في إجازة لين {date}'**
  String bookingDoctorOnLeave(String date);

  /// No description provided for @errorsSlotTaken.
  ///
  /// In ar, this message translates to:
  /// **'هالوقت انحجز، اختر وقت ثاني'**
  String get errorsSlotTaken;

  /// No description provided for @emergencyAlreadyRequested.
  ///
  /// In ar, this message translates to:
  /// **'عندك طلب طوارئ قائم'**
  String get emergencyAlreadyRequested;

  /// No description provided for @reportTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'حجم الملف أكبر من ١٠ ميجابايت'**
  String get reportTooLarge;

  /// No description provided for @reportUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'الصيغة غير مدعومة، اختر PDF أو JPG أو PNG'**
  String get reportUnsupported;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في إشعارات'**
  String get notificationsEmpty;

  /// No description provided for @notificationsTitleBooking.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حجزك'**
  String get notificationsTitleBooking;

  /// No description provided for @notificationsTitleCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الموعد'**
  String get notificationsTitleCancelled;

  /// No description provided for @notificationsTitleReminder2h.
  ///
  /// In ar, this message translates to:
  /// **'موعدك بعد ساعتين'**
  String get notificationsTitleReminder2h;

  /// No description provided for @notificationsTitleReminder24h.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بموعدك'**
  String get notificationsTitleReminder24h;

  /// No description provided for @notificationsAgoNow.
  ///
  /// In ar, this message translates to:
  /// **'الحين'**
  String get notificationsAgoNow;

  /// No description provided for @notificationsAgoMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل دقيقة} =2{قبل دقيقتين} few{قبل {count} دقائق} other{قبل {count} دقيقة}}'**
  String notificationsAgoMinutes(int count);

  /// No description provided for @notificationsAgoHours.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل ساعة} =2{قبل ساعتين} few{قبل {count} ساعات} other{قبل {count} ساعة}}'**
  String notificationsAgoHours(int count);

  /// No description provided for @notificationsAgoDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل يوم} =2{قبل يومين} few{قبل {count} أيام} other{قبل {count} يوم}}'**
  String notificationsAgoDays(int count);

  /// No description provided for @notificationsBodyBooking.
  ///
  /// In ar, this message translates to:
  /// **'موعدك رقم {number} يوم {date} الساعة {time}'**
  String notificationsBodyBooking(String number, String date, String time);

  /// No description provided for @notificationsBodyCancelled.
  ///
  /// In ar, this message translates to:
  /// **'موعدك رقم {number} يوم {date} الساعة {time} تم إلغاؤه'**
  String notificationsBodyCancelled(String number, String date, String time);

  /// No description provided for @notificationsBodyReminder.
  ///
  /// In ar, this message translates to:
  /// **'موعدك يوم {date} الساعة {time}'**
  String notificationsBodyReminder(String date, String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
