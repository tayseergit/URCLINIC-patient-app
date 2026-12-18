import '../mock/mock_data.dart';
import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/home_feed.dart';
import '../models/offer.dart';

/// Clinics, offers, doctors, slots and search.
abstract interface class ClinicRepository {
  Future<HomeFeed> homeFeed();
  Future<List<Offer>> allOffers();
  Future<List<String>> insuranceCompanies();
  Future<List<String>> offerSpecialties();

  /// Offers of one clinic (B4 opened from the clinic page).
  Future<List<Offer>> clinicOffers(String clinicId);

  /// Offers shown on the clinic page (D1) and the total count.
  Future<(List<Offer>, int)> branchOffers(String clinicId);
  Future<Clinic> clinic(String id);

  /// The clinic and offers already loaded for [id], shown in [lang] with no
  /// request. Null when nothing was loaded (always null for the mock).
  (Clinic, List<Offer>)? localizedBranch(String id, String lang);
  Future<List<Clinic>> mapBranches();
  Future<List<Doctor>> doctors({required String clinicId, String? department});
  Future<Doctor> doctor(String id);
  Future<List<DateTime>> bookingDays(String doctorId);
  Future<List<TimeSlot>> slots(String doctorId, DateTime day);

  /// C1 results for [query] and [filter].
  Future<List<SearchResult>> search(String query, SearchFilter filter);

  /// "عرض النتائج (n)" in the C2 filter.
  int searchCount(SearchFilter filter);

  Future<SearchFilterOptions> searchFilterOptions();
}

class MockClinicRepository implements ClinicRepository {
  @override
  Future<HomeFeed> homeFeed() async => MockData.homeFeed;

  @override
  Future<List<Offer>> allOffers() async => MockData.allOffers;

  @override
  Future<List<String>> insuranceCompanies() async =>
      MockData.insuranceCompanies;

  @override
  Future<List<String>> offerSpecialties() async => MockData.offerSpecialties;

  @override
  Future<List<Offer>> clinicOffers(String clinicId) async =>
      MockData.clinicOffers;

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async =>
      (MockData.branchOffers, MockData.branchOffersTotal);

  /// The demo opens the same clinic page from every card.
  @override
  Future<Clinic> clinic(String id) async => MockData.clinic1;

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) => null;

  @override
  Future<List<Clinic>> mapBranches() async => MockData.mapBranches;

  @override
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? department,
  }) async => MockData.doctors;

  /// The demo opens the same doctor page from every card.
  @override
  Future<Doctor> doctor(String id) async => MockData.doctor1;

  @override
  Future<List<DateTime>> bookingDays(String doctorId) async =>
      MockData.bookingDays;

  @override
  Future<List<TimeSlot>> slots(String doctorId, DateTime day) async => [
    ...MockData.morningSlots,
    ...MockData.eveningSlots,
  ];

  // Mock: any filter gives the demo's filtered list (C1-Chips);
  // otherwise any typed text gives the demo's results (C1-AllTypes).
  @override
  Future<List<SearchResult>> search(String query, SearchFilter filter) async {
    if (!filter.isEmpty) return MockData.filteredSearchResults;
    return query.trim().isEmpty ? const [] : MockData.searchResults;
  }

  @override
  int searchCount(SearchFilter filter) => filter.isEmpty
      ? MockData.searchResults.length
      : MockData.filteredSearchResults.length;

  @override
  Future<SearchFilterOptions> searchFilterOptions() async =>
      MockData.searchFilterOptions;
}
