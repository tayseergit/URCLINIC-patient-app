import 'package:equatable/equatable.dart';

enum NotificationType {
  clinicCancelled,
  bookingConfirmed,
  reminder2h,
  reminder24h,
  admin,
  cancelled,
  accountDeletion,

  /// A `kind` this app version does not know. Shown with no action.
  unknown,
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.body,
    required this.createdAt,
    this.title,
    this.read = false,
    this.appointmentNumber,
    this.appointmentAt,
    this.deepLink,
  });

  final int id;
  final NotificationType type;

  /// Server text, shown as-is. Null = the screen shows the default title of
  /// [type] from the ARB files.
  final String? title;

  /// Server text, shown as-is. Empty = the screen builds it from the ARB
  /// files with [appointmentNumber] and [appointmentAt].
  final String body;
  final DateTime createdAt;
  final bool read;
  final int? appointmentNumber;

  /// `payload.day` + `payload.time` of the appointment, when sent.
  final DateTime? appointmentAt;

  /// Screen opened on tap. Null = no action.
  final String? deepLink;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
    appointmentNumber: appointmentNumber,
    appointmentAt: appointmentAt,
    deepLink: deepLink,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    createdAt,
    read,
    appointmentNumber,
    appointmentAt,
    deepLink,
  ];
}

/// One page of GET /notifications.
class NotificationsPage extends Equatable {
  const NotificationsPage({
    required this.items,
    required this.page,
    required this.lastPage,
  });

  final List<AppNotification> items;
  final int page;
  final int lastPage;

  bool get hasMore => page < lastPage;

  @override
  List<Object?> get props => [items, page, lastPage];
}
