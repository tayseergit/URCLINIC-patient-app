import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/patient.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/patients/cubit/patient_form_cubit.dart';
import 'package:urclinic_patient_app/features/profile/cubit/profile_cubits.dart';

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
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

  test('H5 add: empty, relation menu has 9, files from X2', () async {
    final c = PatientFormCubit(MockProfileRepository());
    await settle();
    expect(c.state.dependant, isNull);
    expect(c.state.relations.length, 9);
    c.setRelation('أبناء');
    c.setGender(Gender.female);
    c.addFiles();
    expect(c.state.relation, 'أبناء');
    expect(c.state.files, ['blood-test.pdf', 'xray-2026.jpg']);
  });

  test('H6 patient data is prefilled from the demo', () async {
    final c = PatientFormCubit(MockProfileRepository(), dependantId: 'dep1');
    await settle();
    final d = c.state.dependant!;
    expect(
      [d.firstName, d.secondName, d.lastName],
      ['مريض', 'تابع', 'تجريبي ١'],
    );
    expect(c.state.relation, 'أبناء');
    expect(c.state.gender, Gender.male);
    expect(c.state.birthDate, DateTime(2018, 3, 14));
    expect(d.phone, '5555 0456');
    expect(c.state.files.length, 2);
  });
}
