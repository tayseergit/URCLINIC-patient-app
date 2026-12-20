import '../../core/router/app_routes.dart';
import '../models/app_notification.dart';
import 'server_text.dart';

/// Maps one item of GET /notifications to [AppNotification].
///
/// Real response (checked 2026-12-20): `kind: appointment_confirmed`,
/// `payload: {appointmentId, day, time}`, `createdAt: 'yyyy-MM-dd HH:mm:ss'`.
/// The server sends no title or body, so the screen builds them from ARB.
/// Other kinds are still ASSUMPTION(api) (see BACKEND_NOTIFICATIONS_REQUEST.md):
/// an unknown `kind` becomes [NotificationType.unknown].
abstract final class NotificationMapper {
  static AppNotification map(Map<String, dynamic> json, String lang) {
    final payload = (json['payload'] as Map?)?.cast<String, dynamic>() ?? {};
    final type = typeOf(json['kind']);
    final number = _int(
      payload['appointmentNumber'] ??
          payload['appointmentId'] ??
          payload['number'],
    );
    final title = _text(payload['title'], lang);

    return AppNotification(
      id: _int(json['id']) ?? 0,
      type: type,
      title: title.isEmpty ? null : title,
      body: _text(payload['body'] ?? payload['message'], lang),
      createdAt:
          DateTime.tryParse('${json['createdAt'] ?? ''}')?.toLocal() ??
          DateTime.now(),
      read: json['seen'] == true,
      appointmentNumber: number,
      appointmentAt: DateTime.tryParse(
        '${payload['day'] ?? ''}T${payload['time'] ?? ''}:00',
      ),
      deepLink: _deepLink(type, number),
    );
  }

  /// Tolerant to `snake_case`, `camelCase` and `kebab-case`.
  static NotificationType typeOf(Object? kind) {
    final k = '$kind'.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    return switch (k) {
      'appointmentconfirmed' ||
      'bookingconfirmed' ||
      'booking' ||
      'newbooking' =>
        NotificationType.bookingConfirmed,
      'cliniccancelled' ||
      'cliniccancellation' ||
      'doctorremoved' => NotificationType.clinicCancelled,
      'patientcancelled' ||
      'cancelled' ||
      'appointmentcancelled' => NotificationType.cancelled,
      'reminder2h' || 'reminder2hours' => NotificationType.reminder2h,
      'reminder24h' || 'reminder24hours' => NotificationType.reminder24h,
      'accountdeletion' ||
      'accountdeleted' => NotificationType.accountDeletion,
      'admin' || 'campaign' || 'offer' || 'marketing' => NotificationType.admin,
      _ => NotificationType.unknown,
    };
  }

  /// Where a tap goes (KB: Patient notification routing).
  static String? _deepLink(NotificationType type, int? number) {
    final appointment = number == null
        ? null
        : '${AppRoutes.appointment}?number=$number';
    return switch (type) {
      NotificationType.bookingConfirmed ||
      NotificationType.reminder2h ||
      NotificationType.reminder24h ||
      NotificationType.cancelled => appointment,
      NotificationType.accountDeletion => AppRoutes.pendingDeletion,
      NotificationType.admin => AppRoutes.home,
      NotificationType.clinicCancelled || NotificationType.unknown => null,
    };
  }

  /// A plain string, or a `{ar, en}` map.
  static String _text(Object? v, String lang) =>
      v is String ? v : serverText(v, lang);

  static int? _int(Object? v) => v is int ? v : int.tryParse('$v');
}
