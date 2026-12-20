import 'package:equatable/equatable.dart';

/// A doctor's working times on one weekday.
class WeekdayTimes extends Equatable {
  const WeekdayTimes({required this.enabled, this.times = const []});

  final bool enabled;

  /// `HH:mm` start times offered on that weekday.
  final List<String> times;

  bool get hasTimes => enabled && times.isNotEmpty;

  @override
  List<Object?> get props => [enabled, times];
}

/// Inclusive range of calendar days.
class DateRange extends Equatable {
  const DateRange(this.from, this.to);

  final DateTime from;
  final DateTime to;

  /// True when [day] (a date, time ignored) is inside the range.
  bool contains(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(from) && !d.isAfter(to);
  }

  @override
  List<Object?> get props => [from, to];
}

/// When a doctor works: the weekly template and the leaves (exceptions).
class DoctorSchedule extends Equatable {
  const DoctorSchedule({required this.weekly, this.leaves = const []});

  /// Seven entries, index 0 = Sunday (as the API sends them).
  final List<WeekdayTimes> weekly;
  final List<DateRange> leaves;

  /// The template of [day]'s weekday.
  WeekdayTimes weekday(DateTime day) =>
      weekly[day.weekday % DateTime.daysPerWeek];

  @override
  List<Object?> get props => [weekly, leaves];
}

/// "طبيب" / "طبيبة" (search filter, `Doctor.gender`).
enum DoctorGender { male, female }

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
    this.photoUrl,
    this.departmentIds = const [],
    this.schedule,
    this.gender,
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
  final String? photoUrl;

  /// Server ids of the departments the doctor works in.
  final List<String> departmentIds;

  /// Null when unknown (the mock): every day is then treated as open.
  final DoctorSchedule? schedule;

  /// Null when the server does not say (and for the mock).
  final DoctorGender? gender;

  /// Every shown field: a language switch changes the texts, not the id.
  @override
  List<Object?> get props => [
    id,
    name,
    title,
    specialty,
    services,
    about,
    qualifications,
    hasInstagram,
    photoUrl,
    departmentIds,
    schedule,
    gender,
  ];
}

class TimeSlot extends Equatable {
  const TimeSlot(this.time, {this.booked = false});

  final DateTime time;
  final bool booked;

  bool get isMorning => time.hour < 12;

  @override
  List<Object?> get props => [time, booked];
}
