import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/patient.dart';
import 'package:urclinic_patient_app/data/repositories/api_profile_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/patients/cubit/patient_form_cubit.dart';
import 'package:urclinic_patient_app/features/profile/cubit/profile_cubits.dart';

import 'support/fake_api.dart';

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  apiTests();
  test('H3-Medical-Empty → answers and files (H3-Medical-Filled)', () async {
    final c = MedicalCubit(MockProfileRepository());
    await settle();
    expect(c.state.answers.values, everyElement(isNull));
    expect(c.state.files, isEmpty);
    c.answer('هل لديك مرض الضغط؟', false);
    c.answer('هل أنت مريض سكر؟', true);
    c.addFiles();
    expect(c.state.files, ['blood-test.pdf', 'prescription.jpg']);
  });

  test(
    'H5 add: empty form, relation from the 4 API values, X2 files',
    () async {
      final c = PatientFormCubit(MockProfileRepository());
      await settle();
      expect(c.state.dependant, isNull);
      expect(c.state.status, PatientFormStatus.ready);
      expect(Relationship.values.length, 4);
      c.setRelationship(Relationship.child);
      c.setGender(Gender.female);
      c.addFiles();
      expect(c.state.relationship, Relationship.child);
      expect(c.state.files, ['blood-test.pdf', 'xray-2026.jpg']);
    },
  );

  test('H6 patient data is prefilled from the demo', () async {
    final c = PatientFormCubit(MockProfileRepository(), dependantId: 'dep1');
    await settle();
    final d = c.state.dependant!;
    expect(
      [d.firstName, d.secondName, d.lastName],
      ['مريض', 'تابع', 'تجريبي ١'],
    );
    expect(c.state.relationship, Relationship.child);
    expect(c.state.gender, Gender.male);
    expect(c.state.birthDate, DateTime(2018, 3, 14));
    expect(d.phone, '5555 0456');
    expect(c.state.files.length, 2);
  });
}

class _Api {
  _Api({FakeReply? post, FakeReply? list})
    : api = FakeApi({
        'GET /dependants': list ?? FakeReply(_dependantsJson),
        'POST /dependants': post ?? FakeReply(_dependantJson, status: 201),
      });

  final FakeApi api;

  PatientFormCubit form() => PatientFormCubit(ApiProfileRepository(api.dio()));
}

const _dependantJson = {
  'id': 9,
  'name': {'first': 'سارة', 'middle': 'علي', 'family': 'سالم'},
  'gender': 'female',
  'birthDate': '2018-03-14',
  'civilId': '295010100001',
  'relationship': 'child',
};
const _dependantsJson = [_dependantJson];

void _fill(PatientFormCubit c) {
  c
    ..setFirstName('سارة')
    ..setSecondName('علي')
    ..setLastName('سالم')
    ..setCivilId('295010100001')
    ..setBirthDate(DateTime(2018, 3, 14))
    ..setGender(Gender.female)
    ..setRelationship(Relationship.child);
}

void apiTests() {
  group('dependants API', () {
    test('GET /dependants maps names, relationship and civil id', () async {
      final repo = ApiProfileRepository(_Api().api.dio());
      final d = (await repo.dependants()).single;
      expect(d.id, '9');
      expect(d.displayName, 'سارة علي سالم');
      expect(d.relationship, Relationship.child);
      expect(d.gender, Gender.female);
      expect(d.civilId, '295010100001');
    });

    test('add: sends the API body and ends saved', () async {
      final fake = _Api();
      final c = fake.form();
      await settle();
      _fill(c);
      await c.save();
      expect(c.state.status, PatientFormStatus.saved);
      final sent = fake.api.to('POST /dependants').single.data as Map;
      expect(sent['name'], {
        'first': 'سارة',
        'middle': 'علي',
        'family': 'سالم',
      });
      expect(sent['relationship'], 'child');
      expect(sent['gender'], 'female');
      expect(sent['birthDate'], '2018-03-14');
      expect(sent['civilId'], '295010100001');
    });

    test('incomplete form: validation failure, nothing is sent', () async {
      final fake = _Api();
      final c = fake.form();
      await settle();
      c.setFirstName('سارة');
      await c.save();
      expect(c.state.status, PatientFormStatus.saveFailed);
      expect(c.state.failure?.code, 'validation');
      expect(fake.api.to('POST /dependants'), isEmpty);
    });

    test('422 keeps the form and exposes the field errors', () async {
      final fake = _Api(
        post: const FakeReply({
          'message': 'validation_failed',
          'errors': {
            'civilId': ['invalid'],
          },
        }, status: 422),
      );
      final c = fake.form();
      await settle();
      _fill(c);
      await c.save();
      expect(c.state.status, PatientFormStatus.saveFailed);
      expect(c.state.failure?.fieldErrors['civilId'], 'invalid');
      expect(c.state.firstName, 'سارة', reason: 'input is kept');
    });

    test('edit: unknown dependant id is a load failure', () async {
      final fake = _Api(list: const FakeReply(<Object>[]));
      final c = PatientFormCubit(
        ApiProfileRepository(fake.api.dio()),
        dependantId: '404',
      );
      await settle();
      expect(c.state.status, PatientFormStatus.loadFailed);
    });
  });
}
