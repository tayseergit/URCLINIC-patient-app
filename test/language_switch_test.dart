import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/appointment.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';

/// Answers every request from [routes] and counts them.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, Object> routes;
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    final body = routes[options.path];
    if (body == null) return ResponseBody.fromString('{}', 404);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _branch = {
  'id': 7,
  'clinicName': {'ar': 'عيادة تجريبية ١', 'en': 'Demo Clinic 1'},
  'profile': {
    'name': {'ar': 'فرع السالمية', 'en': 'Salmiya Branch'},
    'address': {'ar': 'السالمية', 'en': 'Salmiya'},
    'departments': [
      {
        'id': 3,
        'name': {'ar': 'تقويم الأسنان', 'en': 'Orthodontics'},
        'services': [
          {
            'id': 11,
            'name': {'ar': 'تقويم شفاف', 'en': 'Clear aligners'},
          },
        ],
      },
    ],
  },
  'doctors': [
    {
      'id': 5,
      'name': {'ar': 'د. طبيب تجريبي ١', 'en': 'Dr. Demo Doctor 1'},
    },
  ],
  'offers': [
    {
      'id': 1,
      'discount': 20,
      'to': '2999-01-01',
      'from': '2020-01-01',
      'serviceIds': [11],
      'text': '',
    },
  ],
  'insuranceIds': [],
  'emergencyOn': false,
};

void main() {
  test(
    'home: switching language re-maps the loaded data, no request',
    () async {
      final adapter = _FakeAdapter({
        '/branches': {
          'adverts': [
            {'branchId': 7, 'type': 'most_searched', 'slot': 1},
          ],
          'branches': [_branch],
        },
      });
      final repo = HomeRepository(Dio()..httpClientAdapter = adapter);
      expect(repo.localized('en'), isNull, reason: 'nothing loaded yet');

      final ar = await repo.fetchHome();
      expect(ar.clinics.single.name, 'عيادة تجريبية ١');
      expect(ar.clinics.single.branch, 'فرع السالمية');
      expect(ar.offers.single.title, 'تقويم شفاف');
      expect(ar.clinics.single.offerLine, 'خصم 20٪ على تقويم شفاف');
      expect(ar.mostSearched.single.name, 'عيادة تجريبية ١');
      final requests = adapter.requests;

      final en = repo.localized('en')!;
      expect(en.clinics.single.name, 'Demo Clinic 1');
      expect(en.clinics.single.branch, 'Salmiya Branch');
      expect(en.clinics.single.address, 'Salmiya');
      expect(en.offers.single.title, 'Clear aligners');
      expect(en.offers.single.clinicLabel, 'Demo Clinic 1 – Salmiya Branch');
      expect(en.clinics.single.offerLine, '20% off on Clear aligners');
      expect(en.mostSearched.single.name, 'Demo Clinic 1');

      expect(repo.localized('ar')!.clinics.single.name, 'عيادة تجريبية ١');
      expect(adapter.requests, requests, reason: 'no new request');
    },
  );

  test(
    'appointments: switching language re-maps the list, no request',
    () async {
      final adapter = _FakeAdapter({
        '/appointments': {
          'last_page': 1,
          'data': [
            {
              'id': 1240,
              'branchId': 7,
              'doctorId': 5,
              'specialityId': 3,
              'day': '2026-12-06',
              'time': '17:30',
              'status': 'confirmed',
              'patient': {
                'name': {'ar': 'مريم', 'en': 'Maryam'},
              },
            },
          ],
        },
        '/branches/7': _branch,
      });
      final repo = ApiAppointmentRepository(Dio()..httpClientAdapter = adapter);
      expect(repo.localized(AppointmentsTab.upcoming, 'en'), isNull);

      final ar = (await repo.list(AppointmentsTab.upcoming)).single;
      expect(ar.clinicLabel, 'عيادة تجريبية ١ – فرع السالمية');
      expect(ar.doctorName, 'د. طبيب تجريبي ١');
      expect(ar.specialty, 'تقويم الأسنان');
      expect(ar.patientName, 'مريم');
      final requests = adapter.requests;

      final en = repo.localized(AppointmentsTab.upcoming, 'en')!.single;
      expect(en.clinicLabel, 'Demo Clinic 1 – Salmiya Branch');
      expect(en.doctorName, 'Dr. Demo Doctor 1');
      expect(en.specialty, 'Orthodontics');
      expect(en.patientName, 'Maryam');
      expect(adapter.requests, requests, reason: 'no new request');
    },
  );
}
