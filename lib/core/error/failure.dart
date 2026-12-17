import 'package:dio/dio.dart';

class Failure implements Exception {
  const Failure({
    this.code,
    this.status,
    this.fieldErrors = const {},
    this.restoreUntil,
  });

  /// Server code (e.g. 'invalid_credentials'), or 'network'.
  final String? code;
  final int? status;

  /// Already localized by the server if it honors X-Locale.
  final Map<String, String> fieldErrors;

  /// Set only when code == 'deletion_pending'.
  final DateTime? restoreUntil;

  static const _messages = <String, ({String ar, String en})>{
    'network': (
      ar: 'تعذر الاتصال بالخادم، تحقق من الإنترنت',
      en: 'Could not reach the server. Check your internet connection',
    ),
    'invalid_credentials': (
      ar: 'البريد أو كلمة المرور غير صحيحة',
      en: 'Incorrect email or password',
    ),
    'deletion_pending': (
      ar: 'الحساب بانتظار الحذف',
      en: 'This account is pending deletion',
    ),
    'sms_unavailable': (
      ar: 'تعذر إرسال رمز التحقق حالياً',
      en: 'The verification code cannot be sent right now',
    ),
    'too_many_requests': (
      ar: 'محاولات كثيرة، انتظر قليلاً',
      en: 'Too many attempts. Please wait a moment',
    ),
    'unknown': (
      ar: 'حدث خطأ، حاول مجدداً',
      en: 'Something went wrong. Please try again',
    ),
  };

  String message(String languageCode) {
    final known = _messages[status == 429 ? 'too_many_requests' : code];
    if (known == null && fieldErrors.isNotEmpty) {
      return fieldErrors.values.first;
    }
    final text = known ?? _messages['unknown']!;
    return languageCode == 'ar' ? text.ar : text.en;
  }

  factory Failure.fromDio(DioException e) {
    final response = e.response;
    if (response == null) return const Failure(code: 'network');

    final data = response.data is Map ? response.data as Map : const {};
    final errors = <String, String>{};
    if (data['errors'] is Map) {
      (data['errors'] as Map).forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          errors['$key'] = '${value.first}';
        }
      });
    }
    return Failure(
      code: data['message']?.toString(),
      status: response.statusCode,
      fieldErrors: errors,
      restoreUntil: DateTime.tryParse('${data['restoreUntil'] ?? ''}'),
    );
  }
}