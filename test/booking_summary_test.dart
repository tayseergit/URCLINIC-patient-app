import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/idempotency_key.dart';
import 'package:urclinic_patient_app/data/models/booking.dart';
import 'package:urclinic_patient_app/data/models/clinic.dart';
import 'package:urclinic_patient_app/data/models/doctor.dart';
import 'package:urclinic_patient_app/data/models/patient.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_summary_cubit.dart';

import 'support/fake_api.dart';

BookingDraft _draft({bool dependant = false}) => BookingDraft(
  doctor: const Doctor(id: '2', name: 'د', title: 't', specialty: 's'),
  clinic: const Clinic(id: '7', name: 'عيادة'),
  department: 'تقويم',
  departmentId: '1',
  dateTime: DateTime(2026, 12, 23, 9, 5),
  patientName: 'مريم',
  dependant: dependant
      ? const Dependant(
          id: '9',
          firstName: 'a',
          secondName: 'b',
          lastName: 'c',
          relationship: Relationship.child,
        )
      : null,
);

const _created = FakeReply({
  'id': 55,
  'branchId': 7,
  'doctorId': 2,
  'day': '2026-12-23',
  'time': '09:05',
}, status: 201);

BookingSummaryCubit _cubit(FakeApi api, {BookingDraft? draft}) =>
    BookingSummaryCubit(
      ApiAppointmentRepository(api.dio()),
      draft ?? _draft(),
      idempotencyKey: 'key-1',
    );

void main() {
  test('books: body, Idempotency-Key header and the new number', () async {
    final api = FakeApi({'POST /appointments': _created});
    final c = _cubit(api);
    await c.confirm();

    expect(c.state.status, BookingSummaryStatus.success);
    expect(c.state.number, 55);
    final call = api.to('POST /appointments').single;
    expect(call.headers['Idempotency-Key'], 'key-1');
    expect(call.data, {
      'branchId': 7,
      'doctorId': 2,
      'day': '2026-12-23',
      'time': '09:05',
      'specialityId': 1,
    });
  });

  test('for a dependant it sends dependantId', () async {
    final api = FakeApi({'POST /appointments': _created});
    await _cubit(api, draft: _draft(dependant: true)).confirm();
    final body = api.to('POST /appointments').single.data as Map;
    expect(body['dependantId'], 9);
  });

  test('time taken: failure slot_taken, nothing booked', () async {
    final api = FakeApi({
      'POST /appointments': const FakeReply({
        'message': 'slot_taken',
      }, status: 409),
    });
    final c = _cubit(api);
    await c.confirm();
    expect(c.state.status, BookingSummaryStatus.failure);
    expect(c.state.slotTaken, isTrue);
    expect(c.state.number, isNull);
  });

  test('a retry after a failure uses the same key and body', () async {
    final api = FakeApi({
      'POST /appointments': const FakeReply({
        'message': 'server_error',
      }, status: 500),
    });
    final c = _cubit(api);
    await c.confirm();
    expect(c.state.status, BookingSummaryStatus.failure);
    expect(c.state.slotTaken, isFalse);

    api.routes['POST /appointments'] = _created;
    await c.confirm();
    expect(c.state.status, BookingSummaryStatus.success);

    final calls = api.to('POST /appointments').toList();
    expect(calls, hasLength(2));
    expect(calls.map((e) => e.headers['Idempotency-Key']).toSet(), {'key-1'});
    expect(calls.first.data, calls.last.data);
  });

  test('rate limit is a failure with a message code', () async {
    final api = FakeApi({
      'POST /appointments': const FakeReply({
        'message': 'throttled',
      }, status: 429),
    });
    final c = _cubit(api);
    await c.confirm();
    expect(c.state.failure?.status, 429);
  });

  test('a booked appointment cannot be booked again', () async {
    final api = FakeApi({'POST /appointments': _created});
    final c = _cubit(api);
    await c.confirm();
    await c.confirm();
    expect(api.to('POST /appointments'), hasLength(1));
  });

  test('every summary gets its own key; keys look like a UUID v4', () {
    final a = newIdempotencyKey(Random(1));
    final b = newIdempotencyKey(Random(2));
    expect(a, isNot(b));
    expect(
      a,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
