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

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        ago: ago,
        read: read ?? this.read,
        appointmentNumber: appointmentNumber,
      );

  @override
  List<Object?> get props => [id, read];
}
