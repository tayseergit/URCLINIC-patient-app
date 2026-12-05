import 'package:equatable/equatable.dart';

class Doctor extends Equatable {
  const Doctor({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    this.services = const [],
    this.about,
    this.qualifications = const [],
    this.hasInstagram = false,
  });

  final String id;

  /// "د. طبيب تجريبي ١"
  final String name;

  /// "أخصائي تقويم الأسنان"
  final String title;

  /// "تقويم الأسنان"
  final String specialty;
  final List<String> services;
  final String? about;
  final List<String> qualifications;
  final bool hasInstagram;

  @override
  List<Object?> get props => [id];
}

class TimeSlot extends Equatable {
  const TimeSlot(this.time, {this.booked = false});

  final DateTime time;
  final bool booked;

  bool get isMorning => time.hour < 12;

  @override
  List<Object?> get props => [time, booked];
}
