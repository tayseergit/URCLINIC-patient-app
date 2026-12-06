import 'package:equatable/equatable.dart';

enum NotificationType {
  clinicCancelled,
  bookingConfirmed,
  reminder2h,
  reminder24h,
  admin,
  cancelled,
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.ago,
    this.read = false,
    this.appointmentNumber,
    this.deepLink,
  });

  final String id;
  final NotificationType type;
  final String title;

  /// Server text, shown as-is.
  final String body;

  /// "قبل ٣ دقائق"
  final String ago;
  final bool read;
  final int? appointmentNumber;

  /// Screen opened on tap (push payload in the real app). Null = no action,
  /// like the demo's first notification.
  final String? deepLink;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    ago: ago,
    read: read ?? this.read,
    appointmentNumber: appointmentNumber,
    deepLink: deepLink,
  );

  @override
  List<Object?> get props => [id, read];
}
