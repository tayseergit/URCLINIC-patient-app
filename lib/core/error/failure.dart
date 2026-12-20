import 'package:dio/dio.dart';

import '../../l10n/app_localizations.dart';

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

  /// Localized, user-facing message for this failure.
  String message(AppLocalizations l10n) =>
      switch (status == 429 ? 'too_many_requests' : code) {
        'network' => l10n.errorsNetwork,
        'invalid_credentials' => l10n.errorsInvalidCredentials,
        'deletion_pending' => l10n.errorsDeletionPending,
        'sms_unavailable' => l10n.errorsSmsUnavailable,
        'too_many_requests' => l10n.errorsTooManyRequests,
        'slot_taken' => l10n.errorsSlotTaken,
        'invalid_code' => l10n.errorsInvalidCode,
        'account_exists' => l10n.errorsAccountExists,
        'sms_cooldown' => l10n.errorsSmsCooldown,
        'emergency_unavailable' => l10n.errorsEmergencyUnavailable,
        'validation' => l10n.commonRequiredFields,
        _ => l10n.errorsUnknown,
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

/// True when [error] means the server could not be reached (no response).
bool isNetworkError(Object error) =>
    error is DioException && error.response == null;
