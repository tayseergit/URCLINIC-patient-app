import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/home_feed.dart';
import '../models/insurance_company.dart';
import '../models/search_branch.dart';

/// The search page (C1) and its filter (C2) over the branches already loaded.
///
/// The filter is applied to the **branches** first; the four result types
/// (doctor, clinic, specialty, service) are then taken from the branches that
/// passed. No request is made here.
abstract final class LocalSearch {
  /// Results for [query] and [filter], in the demo order: doctors, clinics,
  /// specialties, services.
  static List<SearchResult> run(
    List<SearchBranch> branches,
    List<InsuranceCompany> insurers,
    String query,
    SearchFilter filter,
  ) {
    final words = _words(query);
    final insurerIds = {
      for (final c in insurers)
        if (filter.insurers.contains(c.name)) c.id,
    };

    final doctors = <SearchResult>[];
    final clinics = <SearchResult>[];
    final specialties = <SearchResult>[];
    final services = <SearchResult>[];

    for (final b in branches) {
      final c = b.clinic;
      final depts = [
        for (final d in c.departments)
          if (filter.specialties.isEmpty || filter.specialties.contains(d.name))
            d,
      ];
      final deptIds = {for (final d in depts) d.id};
      final pickedDoctors = [
        for (final d in b.doctors)
          if (_doctorMatches(d, filter, depts, deptIds)) d,
      ];

      if (!_branchPasses(b, filter, insurerIds, depts, pickedDoctors)) continue;

      for (final d in pickedDoctors) {
        if (_matches(words, '${d.name} ${d.title}')) {
          doctors.add(
            SearchResult(
              type: SearchResultType.doctor,
              title: d.name,
              targetId: d.id,
              clinicId: c.id,
              clinicLabel: c.label,
              departmentId: d.departmentIds.firstOrNull,
            ),
          );
        }
      }
      if (_matches(words, '${c.name} ${c.branch ?? ''} ${c.area ?? ''}')) {
        clinics.add(
          SearchResult(
            type: SearchResultType.clinic,
            title: c.label,
            targetId: c.id,
            clinicId: c.id,
            clinicLabel: c.label,
          ),
        );
      }
      for (final d in depts) {
        if (filter.services.isNotEmpty &&
            !d.services.any(filter.services.contains)) {
          continue;
        }
        if (_matches(words, d.name)) {
          specialties.add(
            SearchResult(
              type: SearchResultType.specialty,
              title: d.name,
              clinicId: c.id,
              clinicLabel: c.label,
              departmentId: d.id,
              departmentName: d.name,
            ),
          );
        }
        for (final s in d.services) {
          if (filter.services.isNotEmpty && !filter.services.contains(s)) {
            continue;
          }
          if (_matches(words, s)) {
            services.add(
              SearchResult(
                type: SearchResultType.service,
                title: s,
                clinicId: c.id,
                clinicLabel: c.label,
                departmentId: d.id,
                departmentName: d.name,
              ),
            );
          }
        }
      }
    }
    return [...doctors, ...clinics, ...specialties, ...services];
  }

  /// The C2 option lists: what the loaded branches actually offer.
  static SearchFilterOptions options(
    List<SearchBranch> branches,
    List<InsuranceCompany> insurers,
  ) {
    final specialties = <String>{};
    final services = <String>{};
    for (final b in branches) {
      for (final d in b.clinic.departments) {
        specialties.add(d.name);
        services.addAll(d.services);
      }
    }
    List<String> sorted(Iterable<String> v) =>
        v.where((e) => e.isNotEmpty).toSet().toList()..sort();
    return SearchFilterOptions(
      specialties: sorted(specialties),
      clinics: sorted([for (final b in branches) b.clinic.label]),
      services: sorted(services),
      insurers: [for (final c in insurers) c.name],
    );
  }

  /// The doctor keeps the gender, department and service choices.
  static bool _doctorMatches(
    Doctor d,
    SearchFilter filter,
    List<Department> depts,
    Set<String> deptIds,
  ) {
    if (filter.gender != null && d.gender != filter.gender) return false;
    if (filter.specialties.isNotEmpty &&
        !d.departmentIds.any(deptIds.contains)) {
      return false;
    }
    if (filter.services.isNotEmpty &&
        !d.services.any(filter.services.contains)) {
      return false;
    }
    return true;
  }

  static bool _branchPasses(
    SearchBranch b,
    SearchFilter filter,
    Set<int> insurerIds,
    List<Department> depts,
    List<Doctor> doctors,
  ) {
    final c = b.clinic;
    if (filter.clinics.isNotEmpty && !filter.clinics.contains(c.label)) {
      return false;
    }
    if (filter.emergency && !c.emergency) return false;
    if (filter.discounts && c.offerLine == null) return false;
    if (filter.insurers.isNotEmpty &&
        !c.insuranceIds.any(insurerIds.contains)) {
      return false;
    }
    if (filter.specialties.isNotEmpty && depts.isEmpty) return false;
    if (filter.services.isNotEmpty &&
        !depts.any((d) => d.services.any(filter.services.contains))) {
      return false;
    }
    // A gender choice keeps only the clinics that have such a doctor.
    if (filter.gender != null && doctors.isEmpty) return false;
    return true;
  }

  /// True when every typed word is inside [text] (no typed word = matches).
  static bool _matches(List<String> words, String text) {
    if (words.isEmpty) return true;
    final t = _normalize(text);
    return words.every(t.contains);
  }

  static List<String> _words(String query) => [
    for (final w in _normalize(query).split(' '))
      if (w.isNotEmpty) w,
  ];

  /// Lower case, no diacritics or tatweel, and the Arabic letter variants
  /// (أ إ آ، ى، ة) folded, so typing is forgiving.
  static String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
