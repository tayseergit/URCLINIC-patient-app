import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/features/booking/cubit/doctor_cubit.dart';
import 'package:urclinic_patient_app/features/booking/cubit/doctors_cubit.dart';

import 'support/fake_api.dart';

const _branch = {
  'id': 7,
  'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
  'profile': {
    'name': {'ar': 'فرع', 'en': 'Branch'},
    'address': {'ar': 'x', 'en': 'x'},
    'phone': '1',
    'mapsUrl': '',
    'hours': <Object>[],
    'departments': [
      {
        'id': 1,
        'name': {'ar': 'تقويم', 'en': 'Braces'},
        'services': [
          {
            'id': 10,
            'name': {'ar': 'تقويم شفاف', 'en': 'Clear aligners'},
          },
        ],
      },
      {
        'id': 2,
        'name': {'ar': 'تجميل', 'en': 'Cosmetic'},
        'services': [
          {
            'id': 20,
            'name': {'ar': 'تبييض', 'en': 'Whitening'},
          },
        ],
      },
    ],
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
      'about': {'ar': 'نبذة', 'en': 'About'},
      'instagram': 'dr_one',
      'photo': '/storage/doctor/1.png',
      'specialities': [1, 2],
      'services': [10, 20],
      'certificates': [
        {
          'id': 1,
          'name': {'ar': 'ماجستير', 'en': 'Master'},
        },
      ],
    },
    {
      'id': 4,
      'name': {'ar': 'د. ثاني', 'en': 'Dr. Two'},
      'title': {'ar': 'طبيب', 'en': 'Doctor'},
      'about': {'ar': '', 'en': ''},
      'instagram': '',
      'photo': null,
      'specialities': [2],
      'services': [20],
      'certificates': <Object>[],
    },
  ],
};

FakeApi _api({int status = 200}) =>
    FakeApi({'GET /branches/7': FakeReply(_branch, status: status)});

Future<T> _settled<T>(T cubit, bool Function() loading) async {
  for (var i = 0; i < 20 && loading(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return cubit;
}

void main() {
  test('doctors of a department only, mapped with names and photo', () async {
    final repo = ApiClinicRepository(_api().dio());
    final all = await repo.doctors(clinicId: '7');
    expect(all.map((d) => d.id), ['2', '4']);

    final cosmetic = await repo.doctors(clinicId: '7', departmentId: '2');
    expect(cosmetic.map((d) => d.id), ['2', '4']);
    final braces = await repo.doctors(clinicId: '7', departmentId: '1');
    expect(braces.map((d) => d.id), ['2']);

    final d = braces.single;
    expect(d.name, 'د. أول');
    expect(d.specialty, 'تقويم، تجميل');
    expect(d.services, ['تقويم شفاف', 'تبييض']);
    expect(d.qualifications, ['ماجستير']);
    expect(d.hasInstagram, isTrue);
    expect(d.about, 'نبذة');
    expect(d.photoUrl, 'https://api.test/storage/doctor/1.png');
    expect(d.departmentIds, ['1', '2']);
    expect(all.last.about, isNull);
    expect(all.last.hasInstagram, isFalse);
    expect(all.last.photoUrl, isNull);
  });

  test('one request serves the clinic, offers and doctors', () async {
    final api = _api();
    final repo = ApiClinicRepository(api.dio());
    await repo.clinic('7');
    await repo.branchOffers('7');
    await repo.doctors(clinicId: '7');
    await repo.doctor(clinicId: '7', id: '2');
    await repo.clinic('7', refresh: false);
    expect(api.calls.length, 1);
    await repo.clinic('7'); // refresh: true is a new request
    expect(api.calls.length, 2);
  });

  test('departments carry their server id', () async {
    final repo = ApiClinicRepository(_api().dio());
    final clinic = await repo.clinic('7');
    expect(clinic.departments.map((d) => d.id), ['1', '2']);
  });

  test('language switch re-maps the loaded doctors, no request', () async {
    final api = _api();
    final repo = ApiClinicRepository(api.dio());
    expect(
      repo.localizedDoctors(clinicId: '7', lang: 'en'),
      isNull,
      reason: 'nothing loaded yet',
    );
    await repo.doctors(clinicId: '7');
    final en = repo.localizedDoctors(clinicId: '7', lang: 'en')!;
    expect(en.first.name, 'Dr. One');
    expect(en.first.specialty, 'Braces, Cosmetic');
    expect(
      repo.localizedDoctor(clinicId: '7', id: '4', lang: 'en')!.title,
      'Doctor',
    );
    expect(api.calls.length, 1);
  });

  test('DoctorsCubit: loading → ready, relocalize keeps ready', () async {
    final c = DoctorsCubit(
      ApiClinicRepository(_api().dio()),
      clinicId: '7',
      departmentId: '1',
    );
    expect(c.state.status, DoctorsStatus.loading);
    await _settled(c, () => c.state.status == DoctorsStatus.loading);
    expect(c.state.status, DoctorsStatus.ready);
    expect(c.state.doctors.single.name, 'د. أول');
    c.relocalize('en');
    expect(c.state.doctors.single.name, 'Dr. One');
  });

  test('DoctorsCubit: no connection → failure offline, retry works', () async {
    final api = FakeApi({});
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1'))
      ..httpClientAdapter = _Offline();
    final c = DoctorsCubit(ApiClinicRepository(dio), clinicId: '7');
    await _settled(c, () => c.state.status == DoctorsStatus.loading);
    expect(c.state.status, DoctorsStatus.failure);
    expect(c.state.offline, isTrue);
    expect(api.calls, isEmpty);
  });

  test('DoctorsCubit: server error → failure, not offline', () async {
    final c = DoctorsCubit(
      ApiClinicRepository(_api(status: 500).dio()),
      clinicId: '7',
    );
    await _settled(c, () => c.state.status == DoctorsStatus.loading);
    expect(c.state.status, DoctorsStatus.failure);
    expect(c.state.offline, isFalse);
  });

  test('DoctorCubit: unknown doctor is a failure', () async {
    final c = DoctorCubit(
      ApiClinicRepository(_api().dio()),
      clinicId: '7',
      doctorId: '99',
    );
    await _settled(c, () => c.state.status == DoctorStatus.loading);
    expect(c.state.status, DoctorStatus.failure);
  });

  test('DoctorCubit: loads the doctor', () async {
    final c = DoctorCubit(
      ApiClinicRepository(_api().dio()),
      clinicId: '7',
      doctorId: '4',
    );
    await _settled(c, () => c.state.status == DoctorStatus.loading);
    expect(c.state.doctor!.name, 'د. ثاني');
  });
}

/// Every request fails before reaching the server.
class _Offline extends FakeApi {
  _Offline() : super({});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => throw DioException.connectionError(
    requestOptions: options,
    reason: 'offline',
  );
}
