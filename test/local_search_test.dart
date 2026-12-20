import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/home_feed.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/features/search/cubit/search_cubit.dart';

import 'support/fake_api.dart';

Map<String, dynamic> _doctor(
  int id,
  String ar,
  String en,
  String gender,
  List<int> specs,
  List<int> services,
) => {
  'id': id,
  'name': {'ar': ar, 'en': en},
  'title': {'ar': 'استشاري', 'en': 'Consultant'},
  'about': {'ar': '', 'en': ''},
  'gender': gender,
  'instagram': '',
  'photo': null,
  'specialities': specs,
  'services': services,
  'certificates': <Object>[],
  'weekly': <Object>[],
  'exceptions': <Object>[],
};

Map<String, dynamic> _branch({
  required int id,
  required String clinic,
  required String name,
  required List<Map<String, dynamic>> departments,
  required List<Map<String, dynamic>> doctors,
  List<int> insuranceIds = const [],
  bool emergency = false,
}) => {
  'id': id,
  'clinicName': {'ar': clinic, 'en': clinic},
  'profile': {
    'name': {'ar': name, 'en': name},
    'address': {'ar': 'x', 'en': 'x'},
    'phone': '1',
    'mapsUrl': '',
    'hours': <Object>[],
    'departments': departments,
  },
  'logo': null,
  'photo': null,
  'insidePhotos': <Object>[],
  'insuranceIds': insuranceIds,
  'emergencyOn': emergency,
  'offers': <Object>[],
  'doctors': doctors,
};

Map<String, dynamic> _dept(int id, String name, List<(int, String)> services) =>
    {
      'id': id,
      'name': {'ar': name, 'en': name},
      'services': [
        for (final s in services)
          {
            'id': s.$1,
            'name': {'ar': s.$2, 'en': s.$2},
          },
      ],
    };

final _api = FakeApi({
  'GET /branches': FakeReply({
    'branches': [
      _branch(
        id: 1,
        clinic: 'عيادة النخبة',
        name: 'فرع دمشق',
        insuranceIds: [1],
        departments: [
          _dept(1, 'تقويم الأسنان', [(1, 'تقويم شفاف')]),
        ],
        doctors: [
          _doctor(10, 'أحمد', 'Ahmad', 'male', [1], [1]),
        ],
      ),
      _branch(
        id: 2,
        clinic: 'مركز الشفاء',
        name: 'فرع السالمية',
        emergency: true,
        insuranceIds: [2],
        departments: [
          _dept(2, 'طب الأطفال', [(2, 'فحص شامل'), (3, 'تطعيم')]),
        ],
        doctors: [
          _doctor(20, 'نورة الصباح', 'Noura', 'female', [2], [2, 3]),
          _doctor(21, 'فهد العنزي', 'Fahad', 'male', [2], [2]),
        ],
      ),
    ],
    'page': 1,
    'total': 2,
    'adverts': <Object>[],
  }),
  'GET /insurance-companies': const FakeReply([
    {
      'id': 1,
      'name': {'ar': 'الخليج', 'en': 'Gulf'},
      'logo': null,
    },
    {
      'id': 2,
      'name': {'ar': 'الأهلية', 'en': 'Ahleia'},
      'logo': null,
    },
  ]),
});

Future<SearchCubit> _open({
  String query = '',
  SearchFilter? filter,
  ApiClinicRepository? repo,
}) async {
  final c = SearchCubit(
    repo ?? ApiClinicRepository(_api.dio()),
    query: query,
    filter: filter,
  );
  for (var i = 0; i < 30 && c.state.status == SearchStatus.loading; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return c;
}

List<String> _titles(SearchCubit c, SearchResultType t) => [
  for (final r in c.state.results)
    if (r.type == t) r.title,
];

void main() {
  test('typing finds doctors, clinics, specialties and services', () async {
    final c = await _open(query: 'نور');
    expect(_titles(c, SearchResultType.doctor), ['نورة الصباح']);

    await c.setQuery('الشفاء');
    expect(_titles(c, SearchResultType.clinic), ['مركز الشفاء – فرع السالمية']);

    await c.setQuery('اطفال'); // أ / ا and ة / ه are forgiving
    expect(_titles(c, SearchResultType.specialty), ['طب الأطفال']);

    await c.setQuery('تطعيم');
    expect(_titles(c, SearchResultType.service), ['تطعيم']);
    expect(c.state.results.single.departmentName, 'طب الأطفال');
    expect(c.state.results.single.clinicId, '2');
  });

  test('nothing typed and no filter is idle', () async {
    final c = await _open();
    expect(c.state.isIdle, isTrue);
  });

  test('filters keep the matching branches and doctors', () async {
    final c = await _open();
    await c.applyFilter(const SearchFilter(gender: DoctorGender.female));
    expect(_titles(c, SearchResultType.doctor), ['نورة الصباح']);
    expect(_titles(c, SearchResultType.clinic), ['مركز الشفاء – فرع السالمية']);

    await c.applyFilter(const SearchFilter(emergency: true));
    expect(_titles(c, SearchResultType.clinic), ['مركز الشفاء – فرع السالمية']);

    await c.applyFilter(const SearchFilter(insurers: {'الخليج'}));
    expect(_titles(c, SearchResultType.clinic), ['عيادة النخبة – فرع دمشق']);

    await c.applyFilter(const SearchFilter(services: {'تطعيم'}));
    expect(_titles(c, SearchResultType.doctor), ['نورة الصباح']);
    expect(_titles(c, SearchResultType.service), ['تطعيم']);

    await c.applyFilter(const SearchFilter(specialties: {'تقويم الأسنان'}));
    expect(_titles(c, SearchResultType.doctor), ['أحمد']);
  });

  test(
    '"عرض النتائج (n)" counts with the typed text, with no request',
    () async {
      final c = await _open(query: 'فرع');
      final before = _api.calls.length;
      expect(c.countFor(const SearchFilter()), 2);
      expect(c.countFor(const SearchFilter(emergency: true)), 1);
      expect(_api.calls.length, before);
    },
  );

  test('options come from the branches and the companies', () async {
    final c = await _open();
    final o = c.state.options!;
    expect(o.specialties, ['تقويم الأسنان', 'طب الأطفال']);
    expect(o.services, ['تطعيم', 'تقويم شفاف', 'فحص شامل']);
    expect(o.clinics.length, 2);
    expect(o.insurers, ['الخليج', 'الأهلية']);
  });

  test('the branches are loaded once while typing', () async {
    final repo = ApiClinicRepository(_api.dio());
    final c = await _open(repo: repo);
    final loaded = _api.to('GET /branches').length;
    await c.setQuery('ا');
    await c.setQuery('ال');
    expect(_api.to('GET /branches').length, loaded);
  });

  test('a failed load shows the failure state', () async {
    final c = await _open(
      repo: ApiClinicRepository(FakeApi({}).dio()), // 404 for everything
    );
    expect(c.state.status, SearchStatus.failure);
  });
}
