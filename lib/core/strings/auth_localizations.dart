import 'package:flutter/widgets.dart';

class AuthLocalizations {
  const AuthLocalizations._(this.isEnglish);

  final bool isEnglish;

  static AuthLocalizations of(BuildContext context) =>
      AuthLocalizations._(Localizations.localeOf(context).languageCode == 'en');

  String get brand => 'URCLINIC';
  String get tagline =>
      isEnglish ? 'Your clinic, in your hands' : 'عيادتك بين يديك';
  String get email => isEnglish ? 'Email' : 'البريد الإلكتروني';
  String get password => isEnglish ? 'Password' : 'كلمة المرور';
  String get showPassword => isEnglish ? 'Show password' : 'إظهار كلمة المرور';
  String get pickDate => isEnglish ? 'Choose a date' : 'اختر التاريخ';
  String get phone => isEnglish ? 'Phone number' : 'رقم الهاتف';
  String get civilId => isEnglish ? 'Civil ID' : 'الرقم المدني';
  String get firstName => isEnglish ? 'First name' : 'الاسم الأول';
  String get middleName => isEnglish ? 'Middle name' : 'الاسم الأوسط';
  String get familyName => isEnglish ? 'Family name' : 'اسم العائلة';
  String get birthDate => isEnglish ? 'Date of birth' : 'تاريخ الميلاد';
  String get gender => isEnglish ? 'Gender' : 'الجنس';
  String get male => isEnglish ? 'Male' : 'ذكر';
  String get female => isEnglish ? 'Female' : 'أنثى';
  String get emailRequired =>
      isEnglish ? 'Enter your email' : 'يرجى إدخال البريد الإلكتروني';
  String get emailInvalid =>
      isEnglish ? 'Enter a valid email address' : 'يرجى إدخال بريد إلكتروني صحيح';
  String get passwordRequired =>
      isEnglish ? 'Enter your password' : 'يرجى إدخال كلمة المرور';
  String get civilIdInvalid => isEnglish
      ? 'Enter a valid 12-digit Civil ID'
      : 'يرجى إدخال رقم مدني صحيح من ١٢ رقمًا';
  String get requiredFields => isEnglish
      ? 'Complete all required fields'
      : 'يرجى إكمال جميع الحقول المطلوبة';
  String get login => isEnglish ? 'Log in' : 'تسجيل الدخول';
  String get loggingIn => isEnglish ? 'Signing in…' : 'جارٍ تسجيل الدخول…';
  String get createAccount => isEnglish ? 'Create account' : 'إنشاء حساب';
  String get creatingAccount => isEnglish ? 'Creating account…' : 'جارٍ إنشاء الحساب…';
  String get forgotPassword => isEnglish ? 'Forgot password?' : 'هل نسيت كلمة المرور؟';
  String get notMember => isEnglish ? 'Not a member?' : 'لست عضوًا؟';
  String get haveAccount => isEnglish ? 'Already have an account?' : 'لديك حساب؟';
  String get restoreTitle => isEnglish ? 'Restore account' : 'استعادة الحساب';
  String get restoreBody => isEnglish
      ? 'This account is pending deletion. Would you like to restore it?'
      : 'هذا الحساب بانتظار الحذف. هل تريد استعادته؟';
  String get restore => isEnglish ? 'Restore account' : 'استعادة الحساب';
  String get later => isEnglish ? 'Later' : 'لاحقًا';
  String get appleLogin => isEnglish ? 'Continue with Apple' : 'الدخول عبر Apple';
  String get googleLogin => isEnglish ? 'Continue with Google' : 'الدخول عبر Google';
  String get agreePrefix => isEnglish ? 'I agree to the ' : 'أوافق على ';
  String get terms => isEnglish ? 'Terms and Conditions' : 'الشروط والأحكام';
  String get and => isEnglish ? ' and ' : ' و ';
  String get privacy => isEnglish ? 'Privacy Policy' : 'سياسة الخصوصية';
  String get otpTitle => isEnglish ? 'Verification code' : 'رمز التحقق';
  String get otpHeading => isEnglish ? 'Enter the verification code' : 'أدخل رمز التحقق';
  String codeSentTo(String channel, String phoneLastTwo) {
    if (isEnglish) {
      return channel == 'sms'
          ? 'We sent a code by text message to the number ending in $phoneLastTwo'
          : 'We sent a verification code to your email';
    }
    return channel == 'sms'
        ? 'أرسلنا رمزًا برسالة نصية إلى الرقم المنتهي بـ $phoneLastTwo'
        : 'أرسلنا رمز التحقق إلى بريدك الإلكتروني';
  }

  String resendCountdown(String time) => isEnglish
      ? 'You can request a new code in $time'
      : 'يمكنك طلب رمز جديد بعد $time';
  String get resendCode => isEnglish ? 'Resend code' : 'إعادة إرسال الرمز';
  String get verify => isEnglish ? 'Verify' : 'تحقق';
  String get verifying => isEnglish ? 'Verifying…' : 'جارٍ التحقق…';
  String get send => isEnglish ? 'Send' : 'إرسال';
  String get forgotTitle => isEnglish ? 'Forgot password' : 'نسيت كلمة المرور';
  String get resetSent => isEnglish ? 'We sent you a password reset email.' : 'تم إرسال رسالة إعادة تعيين كلمة المرور.';
  String get enableNotifTitle => isEnglish ? 'Enable notifications' : 'فعّل الإشعارات';
  String get enableNotifBody => isEnglish ? 'Get appointment reminders and clinic offers.' : 'لتصلك مواعيدك والتذكيرات والعروض.';
  String get enableNotif => isEnglish ? 'Enable notifications' : 'تفعيل الإشعارات';
  String get back => isEnglish ? 'Back' : 'رجوع';
  String get retry => isEnglish ? 'Try again' : 'أعد المحاولة';
  String get sessionLoading => isEnglish ? 'Checking your session…' : 'جارٍ التحقق من جلستك…';
  String get sessionUnavailable => isEnglish
      ? 'Could not check your session. Check your connection.'
      : 'تعذر التحقق من الجلسة. تحقق من اتصالك بالإنترنت.';
}
