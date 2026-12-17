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

  /// Raw validation details returned by the API.
  final Map<String, String> fieldErrors;

  /// Set only when code == 'deletion_pending'.
  final DateTime? restoreUntil;

  String get localizationKey => switch (status == 429 ? 'too_many_requests' : code) {
    'network' => 'errors.network',
    'invalid_credentials' => 'errors.invalidCredentials',
    'deletion_pending' => 'errors.deletionPending',
    'sms_unavailable' => 'errors.smsUnavailable',
    'too_many_requests' => 'errors.tooManyRequests',
    'validation' => 'errors.validation',
    _ => 'errors.unknown',
  };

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
