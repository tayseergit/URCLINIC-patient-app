import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/advert.dart';
import 'package:urclinic_patient_app/data/models/clinic.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';
import 'package:urclinic_patient_app/features/home/cubit/home_cubit.dart';
import 'package:urclinic_patient_app/features/offers/cubit/offers_cubit.dart';

/// Returns the demo clinics so the counts below stay checkable.
class _FakeHomeRepository extends HomeRepository {
  _FakeHomeRepository() : super(Dio());

  @override
  Future<HomeRemote> fetchHome() async => (
    adverts: const <Advert>[],
    offers: MockData.homeFeed.offers,
    clinics: MockData.homeFeed.clinics,
    mostSearched: const <Clinic>[],
  );
}

/// Counts must match the numbers printed in the demo.
void main() {
  final repo = MockClinicRepository();

  test('B3: "عرض النتائج (٥)" empty, "(٢)" emergency + discounts', () async {
    final cubit = HomeCubit(
      repo,
      _FakeHomeRepository(),
      MockAppointmentRepository(),
    );
    await cubit.load();
    expect(cubit.countFor(const HomeFilter()), 5);
    expect(
      cubit.countFor(const HomeFilter(emergency: true, discounts: true)),
      2,
    );
    expect(const HomeFilter(emergency: true, discounts: true).activeCount, 2);
  });

  test('B5: "(٥)" empty, "(١)" تقويم الأسنان; B4-Filtered shows 2', () async {
    final cubit = OffersCubit(repo);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.countFor(const OffersFilter()), 5);
    expect(
      cubit.countFor(const OffersFilter(specialties: {'تقويم الأسنان'})),
      1,
    );
    expect(
      cubit.countFor(
        const OffersFilter(
          specialties: {'تقويم الأسنان'},
          services: {'تنظيف الأسنان'},
        ),
      ),
      2,
    );
  });

  test('B4-Offers-FromClinic: 3 offers, "فلتر (١)"', () async {
    final cubit = OffersCubit(
      repo,
      clinicId: 'c1',
      clinicName: 'عيادة تجريبية ١',
    );
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.offers.length, 3);
    expect(cubit.state.filter.count, 1);
    await cubit.removeValue('عيادة تجريبية ١');
    expect(cubit.state.offers.length, 5); // back to all offers (B4-Offers)
  });
}
