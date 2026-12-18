import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/doctor.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_calendar.dart';

const _open = WeekdayTimes(enabled: true, times: ['10:00']);
const _closed = WeekdayTimes(enabled: false);

/// Works every weekday except Sunday (index 0) and Saturday (index 6).
const _schedule = DoctorSchedule(
  weekly: [_closed, _open, _open, _open, _open, _open, _closed],
);

void main() {
  // Wednesday 16 December 2026.
  final now = DateTime(2026, 12, 16, 14, 30);

  test('the strip starts on the Friday before today, not on today', () {
    final c = BookingCalendar(now: now, schedule: _schedule);
    expect(c.days.first.date, DateTime(2026, 12, 11));
    expect(c.days.first.date.weekday, DateTime.friday);
  });

  test('today is the Friday itself: the strip starts today', () {
    final c = BookingCalendar(now: DateTime(2026, 12, 18), schedule: _schedule);
    expect(c.days.first.date, DateTime(2026, 12, 18));
  });

  test('days before today and after 90 days cannot be chosen', () {
    final c = BookingCalendar(now: now, schedule: _schedule);
    expect(c.dayOf(DateTime(2026, 12, 15))!.isSelectable, isFalse);
    expect(c.dayOf(DateTime(2026, 12, 16))!.isSelectable, isTrue);
    // Day 90 is today + 89.
    expect(c.last, DateTime(2027, 3, 15));
    expect(c.dayOf(DateTime(2027, 3, 15))!.isSelectable, isTrue);
    expect(c.dayOf(DateTime(2027, 3, 16))?.isSelectable ?? false, isFalse);
    expect(c.days.last.date.isBefore(DateTime(2027, 3, 22)), isTrue);
  });

  test('weekdays the doctor does not work stay open but have no times', () {
    final c = BookingCalendar(now: now, schedule: _schedule);
    final sunday = c.dayOf(DateTime(2026, 12, 20))!;
    expect(sunday.isOpen, isTrue);
    expect(sunday.hasTimes, isFalse);
    expect(c.dayOf(DateTime(2026, 12, 21))!.hasTimes, isTrue);
  });

  test('a leave range greys its days and points to the last leave day', () {
    final c = BookingCalendar(
      now: now,
      schedule: DoctorSchedule(
        weekly: _schedule.weekly,
        leaves: [DateRange(DateTime(2026, 12, 17), DateTime(2026, 12, 18))],
      ),
    );
    final thursday = c.dayOf(DateTime(2026, 12, 17))!;
    expect(thursday.status, BookingDayStatus.leave);
    expect(thursday.leaveEnd, DateTime(2026, 12, 18));
    expect(c.dayOf(DateTime(2026, 12, 18))!.leaveEnd, DateTime(2026, 12, 18));
    expect(c.dayOf(DateTime(2026, 12, 19))!.status, BookingDayStatus.open);
  });

  test('a single-day leave ends on itself', () {
    final c = BookingCalendar(
      now: now,
      schedule: DoctorSchedule(
        weekly: _schedule.weekly,
        leaves: [DateRange(DateTime(2026, 12, 18), DateTime(2026, 12, 18))],
      ),
    );
    expect(c.dayOf(DateTime(2026, 12, 18))!.leaveEnd, DateTime(2026, 12, 18));
  });

  test('opens on the first open day with times, skipping leave', () {
    final c = BookingCalendar(
      now: now,
      schedule: DoctorSchedule(
        weekly: _schedule.weekly,
        leaves: [DateRange(DateTime(2026, 12, 16), DateTime(2026, 12, 17))],
      ),
    );
    // Wed 16 and Thu 17 are leave, Fri 18 works.
    expect(c.firstBookable!.date, DateTime(2026, 12, 18));
  });

  test('a doctor with no times at all: opens on the first chosen day', () {
    final c = BookingCalendar(
      now: now,
      schedule: const DoctorSchedule(
        weekly: [_closed, _closed, _closed, _closed, _closed, _closed, _closed],
      ),
    );
    expect(c.firstBookable!.date, DateTime(2026, 12, 16));
    expect(c.firstBookable!.hasTimes, isFalse);
  });

  test('unknown schedule (null): every day in the window is open', () {
    final c = BookingCalendar(now: now, schedule: null);
    expect(
      c.days.where((d) => d.isSelectable).every((d) => d.isOpen && d.hasTimes),
      isTrue,
    );
  });
}
