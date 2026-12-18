import 'package:equatable/equatable.dart';

import '../../../data/models/doctor.dart';

/// What a day of the booking strip allows.
enum BookingDayStatus {
  /// Can be chosen (it may still have no times, see [BookingDay.hasTimes]).
  open,

  /// The doctor is on leave: shown grey with "إجازة", cannot be chosen.
  leave,

  /// Before today or past the booking window: cannot be chosen.
  unavailable,
}

class BookingDay extends Equatable {
  const BookingDay(
    this.date,
    this.status, {
    this.hasTimes = true,
    this.leaveEnd,
  });

  /// A date; the time is always midnight.
  final DateTime date;
  final BookingDayStatus status;

  /// The doctor's weekly template has times on this weekday.
  final bool hasTimes;

  /// Last day of the leave this day belongs to (only for [BookingDayStatus.leave]).
  final DateTime? leaveEnd;

  bool get isSelectable => status != BookingDayStatus.unavailable;
  bool get isOpen => status == BookingDayStatus.open;

  @override
  List<Object?> get props => [date, status, hasTimes, leaveEnd];
}

/// The days of the booking strip, built from a doctor's weekly times and
/// leaves with no request. The strip starts on the Friday on or before today
/// (days before today are shown but cannot be chosen) and runs
/// [windowDays] days from today.
class BookingCalendar {
  BookingCalendar({
    required DateTime now,
    required this.schedule,
    this.windowDays = 90,
  }) : today = DateTime(now.year, now.month, now.day) {
    final start = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - DateTime.friday + 7) % 7,
    );
    last = DateTime(today.year, today.month, today.day + windowDays - 1);
    final count = last.difference(start).inDays + 1;
    days = [
      for (var i = 0; i < count; i++)
        _day(DateTime(start.year, start.month, start.day + i)),
    ];
  }

  final DateTime today;
  final int windowDays;

  /// Null when unknown (the mock): every day is open.
  final DoctorSchedule? schedule;

  /// Last day that can be booked.
  late final DateTime last;
  late final List<BookingDay> days;

  /// A null schedule (unknown) leaves every day open.
  bool _onLeave(DateTime d) =>
      schedule?.leaves.any((r) => r.contains(d)) ?? false;

  BookingDay _day(DateTime d) {
    if (d.isBefore(today) || d.isAfter(last)) {
      return BookingDay(d, BookingDayStatus.unavailable);
    }
    if (_onLeave(d)) {
      var end = d;
      while (_onLeave(DateTime(end.year, end.month, end.day + 1))) {
        end = DateTime(end.year, end.month, end.day + 1);
      }
      return BookingDay(d, BookingDayStatus.leave, leaveEnd: end);
    }
    return BookingDay(
      d,
      BookingDayStatus.open,
      hasTimes: schedule?.weekday(d).hasTimes ?? true,
    );
  }

  BookingDay? dayOf(DateTime d) {
    final date = DateTime(d.year, d.month, d.day);
    return days.where((e) => e.date == date).firstOrNull;
  }

  /// The day the form opens on: the first open day that has times, else the
  /// first day that can be chosen, else none.
  BookingDay? get firstBookable =>
      days.where((d) => d.isOpen && d.hasTimes).firstOrNull ??
      days.where((d) => d.isSelectable).firstOrNull;
}
