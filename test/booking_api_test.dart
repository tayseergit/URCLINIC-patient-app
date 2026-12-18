import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_calendar.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_cubit.dart';

import 'support/fake_api.dart';

const _weekday = {
  'enabled': true,
  'times': ['09:00', '17:00'],
};
const _off = {'enabled': false, 'times': <String>[]};

/// Works Monday–Friday, on leave Monday 21 and Tuesday 22 December 2026.
const _branch = {
  'id': 7,
  'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
  'profile': {
    'name': {'ar': 'فرع', 'en': 'Branch'},
    'address': {'ar': 'x', 'en': 'x'},
    'phone': '1',
    'mapsUrl': '',
    'hours': <Object>[],
    'departments': <Object>[],
  },
  'logo': null,
  'photo': null,
  'insidePhotos': <Object>[],
  'insuranceIds': <Object>[],
  'emergencyOn': false,
  'offers': <Object>[],
  'doctors': [
    {
      'id': 2,
      'name': {'ar': 'د. أول', 'en': 'Dr. One'},
      'title': {'ar': 'استشاري', 'en': 'Consultant'},
      'about': {'ar': '', 'en': ''},
      'instagram': '',
      'photo': null,
      'specialities': [1],
      'services': <Object>[],
      'certificates': <Object>[],
      'weekly': [_off, _weekday, _weekday, _weekday, _weekday, _weekday, _off],
      'exceptions': [
        {'id': 4, 'kind': 'leave', 'from': '2026-12-21', 'to': '2026-12-22'},
      ],
    },
  ],
};

const _times = {
  'day': '2026-12-23',
  'times': [
    {'time': '09:00', 'available': true},
    {'time': '17:00', 'available': false},
  ],
};

FakeApi _api() => FakeApi({
  'GET /branches/7': const FakeReply(_branch),
  'GET /branches/7/doctors/2/times': const FakeReply(_times),
});

Future<BookingCubit> _open(FakeApi api, DateTime now) async {
  final c = BookingCubit(
    ApiClinicRepository(api.dio()),
    MockProfileRepository(),
    clinicId: '7',
    doctorId: '2',
    now: () => now,
  );
  await _settled(c);
  return c;
}

Future<void> _settled(BookingCubit c) async {
  for (var i = 0; i < 30; i++) {
    final s = c.state;
    final done =
        s.status == BookingStatus.failure ||
        (s.status == BookingStatus.ready &&
            s.slotsStatus != SlotsStatus.loading);
    if (done) return;
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  // Sunday 20 December 2026: Sunday has no times, Mon 21 and Tue 22 are
  // leave, so the form opens on Wednesday 23.
  final sunday = DateTime(2026, 12, 20, 10);

  test('opens on the first open day with times and loads its times', () async {
    final api = _api();
    final c = await _open(api, sunday);

    expect(c.state.status, BookingStatus.ready);
    expect(c.state.selectedDay!.date, DateTime(2026, 12, 23));
    expect(c.state.slotsStatus, SlotsStatus.ready);
    expect(c.state.slots.map((s) => s.booked), [false, true]);
    expect(c.state.period, SlotPeriod.morning);
    expect(c.state.canContinue, isFalse);

    final request = api.to('GET /branches/7/doctors/2/times').single;
    expect(request.queryParameters, {'day': '2026-12-23'});
    // Doctor, clinic and offers share the one branch request.
    expect(api.to('GET /branches/7').length, 1);
  });

  test('the strip starts on the Friday before today', () async {
    final c = await _open(_api(), sunday);
    expect(c.state.days.first.date, DateTime(2026, 12, 18));
    expect(c.state.days.first.date.weekday, DateTime.friday);
  });

  test('a leave day is chosen without a request and has no times', () async {
    final api = _api();
    final c = await _open(api, sunday);
    api.calls.clear();

    await c.selectDay(DateTime(2026, 12, 21));
    expect(c.state.selectedDay!.status, BookingDayStatus.leave);
    expect(c.state.selectedDay!.leaveEnd, DateTime(2026, 12, 22));
    expect(c.state.slotsStatus, SlotsStatus.idle);
    expect(c.state.slots, isEmpty);
    expect(api.calls, isEmpty);
  });

  test('a day the doctor does not work loads nothing', () async {
    final api = _api();
    final c = await _open(api, sunday);
    api.calls.clear();

    await c.selectDay(DateTime(2026, 12, 27)); // Sunday
    expect(c.state.slotsStatus, SlotsStatus.idle);
    expect(api.calls, isEmpty);
  });

  test('a past day cannot be chosen', () async {
    final c = await _open(_api(), sunday);
    await c.selectDay(DateTime(2026, 12, 18));
    expect(c.state.selectedDay!.date, DateTime(2026, 12, 23));
  });

  test('changing day clears the chosen time', () async {
    final c = await _open(_api(), sunday);
    c.selectSlot(c.state.slots.first);
    expect(c.state.canContinue, isTrue);
    await c.selectDay(DateTime(2026, 12, 24));
    expect(c.state.selectedSlot, isNull);
  });

  test('a booked time cannot be chosen', () async {
    final c = await _open(_api(), sunday);
    c.selectSlot(c.state.slots.last);
    expect(c.state.selectedSlot, isNull);
  });

  test('today: times that already passed are hidden', () async {
    final c = await _open(_api(), DateTime(2026, 12, 23, 12));
    expect(c.state.selectedDay!.date, DateTime(2026, 12, 23));
    expect(c.state.slots.map((s) => s.time.hour), [17]);
  });

  test('the draft carries the chosen day and time', () async {
    final c = await _open(_api(), sunday);
    c.selectSlot(c.state.slots.first);
    final d = c.draft(department: 'تقويم');
    expect(d.dateTime, DateTime(2026, 12, 23, 9));
    expect(d.doctor.id, '2');
  });

  test('times failing keeps the form, retry reloads them', () async {
    final api = _api()..routes.remove('GET /branches/7/doctors/2/times');
    final c = await _open(api, sunday);
    expect(c.state.status, BookingStatus.ready);
    expect(c.state.slotsStatus, SlotsStatus.failure);
    expect(c.state.slotsOffline, isFalse);

    api.routes['GET /branches/7/doctors/2/times'] = const FakeReply(_times);
    await c.retrySlots();
    expect(c.state.slotsStatus, SlotsStatus.ready);
    expect(c.state.slots, hasLength(2));
  });

  test('the branch failing is a full failure, retry works', () async {
    final api = FakeApi({});
    final c = await _open(api, sunday);
    expect(c.state.status, BookingStatus.failure);

    api.routes['GET /branches/7'] = const FakeReply(_branch);
    api.routes['GET /branches/7/doctors/2/times'] = const FakeReply(_times);
    await c.load();
    await _settled(c);
    expect(c.state.status, BookingStatus.ready);
  });
}
