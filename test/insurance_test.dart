import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/clinic.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/utils/branch_mapper.dart';
import 'package:urclinic_patient_app/features/clinic/cubit/clinic_cubit.dart';
import 'package:urclinic_patient_app/features/home/cubit/home_cubit.dart';

import 'support/fake_api.dart';

void main() {
  const accepts12 = Clinic(id: '1', name: 'أ', insuranceIds: [1, 2]);
  const accepts3 = Clinic(id: '2', name: 'ب', insuranceIds: [3]);
  const none = Clinic(id: '3', name: 'ج');

  test('BranchMapper keeps Branch.insuranceIds', () {
    final clinic = BranchMapper.clinic({
      'id': 2,
      'clinicName': {'ar': 'الشفاء', 'en': 'Shifa'},
      'insuranceIds': [1, 2],
    }, 'ar');
    expect(clinic.insuranceIds, [1, 2]);
    expect(clinic.acceptsInsurance, isTrue);
    expect(BranchMapper.clinic({'id': 3}, 'ar').acceptsInsurance, isFalse);
  });

  test('home filter: any selected company matches (OR)', () {
    const f = HomeFilter(insurerIds: {2, 3});
    expect(f.matches(accepts12), isTrue);
    expect(f.matches(accepts3), isTrue);
    expect(f.matches(none), isFalse);
    expect(const HomeFilter(insurerIds: {5}).matches(accepts12), isFalse);
    expect(const HomeFilter().matches(none), isTrue);
    expect(f.activeCount, 1);
  });

  test(
    'clinic page lists only the companies its insuranceIds point to',
    () async {
      final cubit = ClinicCubit(MockClinicRepository(), 'c1');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, ClinicStatus.ready);
      expect(
        cubit.state.insurers.map((c) => c.name),
        MockData.insuranceCompanies.take(3).map((c) => c.name),
      );
    },
  );

  const companies = [
    {
      'id': 1,
      'name': {'ar': 'الخليج للتأمين', 'en': 'Gulf Insurance'},
      'logo': null,
    },
  ];

  test(
    'insurance companies are loaded once and re-mapped per language',
    () async {
      final api = FakeApi({
        'GET /insurance-companies': const FakeReply(companies),
      });
      final repo = ApiClinicRepository(api.dio());

      expect((await repo.insuranceCompanies()).single.name, 'الخليج للتأمين');
      await repo.insuranceCompanies(refresh: false);
      expect(api.to('GET /insurance-companies').length, 1);

      expect(
        repo.localizedInsuranceCompanies('en')!.single.name,
        'Gulf Insurance',
      );
      // A screen opened after the switch gets English with no new request.
      expect(
        (await repo.insuranceCompanies(refresh: false)).single.name,
        'Gulf Insurance',
      );
      expect(api.to('GET /insurance-companies').length, 1);

      await repo.insuranceCompanies(); // pull to refresh
      expect(api.to('GET /insurance-companies').length, 2);
    },
  );
}
