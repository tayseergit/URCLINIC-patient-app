import '../mock/mock_data.dart';
import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/home_feed.dart';
import '../models/insurance_company.dart';
import '../models/offer.dart';

/// Clinics, offers, doctors, slots and search.
abstract interface class ClinicRepository {
  Future<HomeFeed> homeFeed();
  Future<List<Offer>> allOffers();
  Future<List<String>> offerSpecialties();

  /// Every insurance company (GET /insurance-companies). A branch lists the
  /// ones it accepts by id in `Clinic.insuranceIds`. [refresh] false reuses
  /// the list already loaded, if any.
  Future<List<InsuranceCompany>> insuranceCompanies({bool refresh = true});

  /// The companies already loaded, shown in [lang] with no request. Null when
  /// nothing was loaded (always null for the mock).
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang);

  /// Offers of one clinic (B4 opened from the clinic page).
  Future<List<Offer>> clinicOffers(String clinicId);

  /// Offers shown on the clinic page (D1) and the total count.
  Future<(List<Offer>, int)> branchOffers(String clinicId);

  /// [refresh] false reuses the branch already loaded for [id], if any.
  Future<Clinic> clinic(String id, {bool refresh = true});

  /// The clinic and offers already loaded for [id], shown in [lang] with no
  /// request. Null when nothing was loaded (always null for the mock).
  (Clinic, List<Offer>)? localizedBranch(String id, String lang);
  Future<List<Clinic>> mapBranches();
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  });
  Future<Doctor> doctor({required String clinicId, required String id});

  /// The doctors / doctor already loaded, shown in [lang] with no request.
  /// Null when nothing was loaded (always null for the mock).
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  });
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  });

  /// Times of [doctorId] on [day] (GET /times); booked ones are `booked`.
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  });

  /// C1 results for [query] and [filter].
  Future<List<SearchResult>> search(String query, SearchFilter filter);

  /// "عرض النتائج (n)" in the C2 filter: the results [query] and [filter]
  /// would give. Call it after [search] / [searchFilterOptions] loaded.
  int searchCount(String query, SearchFilter filter);

  Future<SearchFilterOptions> searchFilterOptions();
}

class MockClinicRepository implements ClinicRepository {
  @override
  Future<HomeFeed> homeFeed() async => MockData.homeFeed;

  @override
  Future<List<Offer>> allOffers() async => MockData.allOffers;

  @override
  Future<List<String>> offerSpecialties() async => MockData.offerSpecialties;

  @override
  Future<List<InsuranceCompany>> insuranceCompanies({
    bool refresh = true,
  }) async => MockData.insuranceCompanies;

  @override
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang) => null;

  @override
  Future<List<Offer>> clinicOffers(String clinicId) async =>
      MockData.clinicOffers;

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async =>
      (MockData.branchOffers, MockData.branchOffersTotal);

  /// The demo opens the same clinic page from every card.
  @override
  Future<Clinic> clinic(String id, {bool refresh = true}) async =>
      MockData.clinic1;

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) => null;

  @override
  Future<List<Clinic>> mapBranches() async => MockData.mapBranches;

  @override
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  }) async => MockData.doctors;

  @override
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  }) => null;

  @override
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  }) => null;

  /// The demo opens the same doctor page from every card.
  @override
  Future<Doctor> doctor({required String clinicId, required String id}) async =>
      MockData.doctor1;

  /// The demo's times moved onto the requested [day].
  @override
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  }) async => [
    for (final s in [...MockData.morningSlots, ...MockData.eveningSlots])
      TimeSlot(
        DateTime(day.year, day.month, day.day, s.time.hour, s.time.minute),
        booked: s.booked,
      ),
  ];

  // Mock: any filter gives the demo's filtered list (C1-Chips);
  // otherwise any typed text gives the demo's results (C1-AllTypes).
  @override
  Future<List<SearchResult>> search(String query, SearchFilter filter) async {
    if (!filter.isEmpty) return MockData.filteredSearchResults;
    return query.trim().isEmpty ? const [] : MockData.searchResults;
  }

  @override
  int searchCount(String query, SearchFilter filter) => filter.isEmpty
      ? MockData.searchResults.length
      : MockData.filteredSearchResults.length;

  @override
  Future<SearchFilterOptions> searchFilterOptions() async =>
      MockData.searchFilterOptions;
}
