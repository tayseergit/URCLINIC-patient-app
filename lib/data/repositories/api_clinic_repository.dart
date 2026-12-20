import 'package:dio/dio.dart';

import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/insurance_company.dart';
import '../models/home_feed.dart';
import '../models/offer.dart';
import '../models/search_branch.dart';
import '../utils/branch_mapper.dart';
import '../utils/local_search.dart';
import '../utils/server_text.dart';
import 'clinic_repository.dart';

/// Branch data from GET /branches/{id}: the clinic page, its offers and its
/// doctors all come from that one response. Search runs locally on all the
/// branches. Slots and the map are not connected yet and still come from the
/// mock.
class ApiClinicRepository extends MockClinicRepository {
  ApiClinicRepository(this._dio);

  final Dio _dio;

  // The raw branch is kept so a language switch re-maps it with no request,
  // and so every screen of one clinic shares a single request.
  final _raw = <String, Map<String, dynamic>>{};
  final _lang = <String, String>{};

  /// Server ids are numbers; the mock flows (booking demo) still use ids
  /// like `c1`, which stay on the mock.
  static bool _isServerId(String id) => int.tryParse(id) != null;

  Future<Map<String, dynamic>> _branch(
    String id, {
    bool refresh = false,
  }) async {
    if (refresh || !_raw.containsKey(id)) {
      final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
      _raw[id] = r.data ?? const {};
      _lang[id] = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
    }
    return _raw[id]!;
  }

  String get _base => _dio.options.baseUrl;

  // GET /insurance-companies as sent (both languages), so a language switch
  // re-maps the names with no request.
  List<Map<String, dynamic>>? _insurers;

  // The language the names were last shown in, so a screen opened after a
  // language switch reuses the list without asking the server again.
  String _insurersLang = 'ar';

  @override
  Future<List<InsuranceCompany>> insuranceCompanies({
    bool refresh = true,
  }) async {
    if (refresh || _insurers == null) {
      final r = await _dio.get<List<dynamic>>('/insurance-companies');
      _insurers = (r.data ?? const []).cast<Map<String, dynamic>>();
      _insurersLang = r.requestOptions.headers['X-Locale'] == 'en'
          ? 'en'
          : 'ar';
    }
    return _insurerNames(_insurersLang);
  }

  @override
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang) {
    if (_insurers == null) return null;
    // The app is showing [lang] now: the branches are read in it too.
    _insurersLang = lang;
    _allLang = lang;
    return _insurerNames(lang);
  }

  List<InsuranceCompany> _insurerNames(String lang) => [
    for (final c in _insurers ?? const <Map<String, dynamic>>[])
      InsuranceCompany(
        id: c['id'] as int,
        name: serverText(c['name'], lang),
        logoUrl: (c['logo'] as String?)?.isNotEmpty == true
            ? c['logo'] as String
            : null,
      ),
  ];

  // Every published branch (all pages of GET /branches), kept for the offers
  // list and its filter options.
  List<Map<String, dynamic>> _allBranches = const [];
  String _allLang = 'ar';
  bool _branchesLoaded = false;

  /// Safety stop so a wrong `total` can never loop forever.
  static const _maxPages = 50;

  Future<void> _loadAllBranches() async {
    final branches = <Map<String, dynamic>>[];
    var lang = 'ar';
    for (var page = 1; page <= _maxPages; page++) {
      final r = await _dio.get<Map<String, dynamic>>(
        '/branches',
        queryParameters: {'page': page},
      );
      lang = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
      final data = r.data ?? const <String, dynamic>{};
      final items = (data['branches'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      branches.addAll(items);
      final total = data['total'] as int? ?? branches.length;
      if (items.isEmpty || branches.length >= total) break;
    }
    _allBranches = branches;
    _allLang = lang;
    _branchesLoaded = true;
    _index = null;
  }

  /// Active offers of every branch (B4). Loaded again on each call so they
  /// always come in the current language.
  @override
  Future<List<Offer>> allOffers() async {
    await _loadAllBranches();
    return [for (final b in _allBranches) ...BranchMapper.offers(b, _allLang)];
  }

  // -------------------------------------------------------------- search
  // The search page works on the branches above, read once: no request is
  // made while typing or filtering (see [LocalSearch]).
  List<SearchBranch>? _index;
  String _indexLang = 'ar';

  /// Loads what the search needs, once: every branch and the companies.
  Future<void> _prepareSearch() async {
    if (!_branchesLoaded) await _loadAllBranches();
    if (_insurers == null) {
      try {
        await insuranceCompanies(refresh: false);
      } on DioException {
        // Only the insurance filter is lost; the search still works.
      }
    }
  }

  List<SearchBranch> get _searchBranches {
    if (_index == null || _indexLang != _allLang) {
      _indexLang = _allLang;
      _index = [
        for (final b in _allBranches)
          SearchBranch(
            clinic: BranchMapper.clinic(b, _allLang, baseUrl: _base),
            doctors: BranchMapper.doctors(b, _allLang, baseUrl: _base),
          ),
      ];
    }
    return _index!;
  }

  List<InsuranceCompany> get _companies => _insurerNames(_allLang);

  @override
  Future<List<SearchResult>> search(String query, SearchFilter filter) async {
    await _prepareSearch();
    return LocalSearch.run(_searchBranches, _companies, query, filter);
  }

  @override
  int searchCount(String query, SearchFilter filter) =>
      LocalSearch.run(_searchBranches, _companies, query, filter).length;

  @override
  Future<SearchFilterOptions> searchFilterOptions() async {
    await _prepareSearch();
    return LocalSearch.options(_searchBranches, _companies);
  }

  /// Departments that have an active offer: the B5 "التخصص" options.
  /// Read from the branches [allOffers] already loaded.
  @override
  Future<List<String>> offerSpecialties() async => {
    for (final o in [
      for (final b in _allBranches) ...BranchMapper.offers(b, _allLang),
    ])
      ?o.specialty,
  }.toList()..sort();

  @override
  Future<Clinic> clinic(String id, {bool refresh = true}) async {
    if (!_isServerId(id)) return super.clinic(id);
    final branch = await _branch(id, refresh: refresh);
    return BranchMapper.clinic(branch, _lang[id]!, baseUrl: _base);
  }

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async {
    if (!_isServerId(clinicId)) return super.branchOffers(clinicId);
    final offers = BranchMapper.offers(
      await _branch(clinicId),
      _lang[clinicId]!,
    );
    return (offers, offers.length);
  }

  @override
  Future<List<Offer>> clinicOffers(String clinicId) async =>
      _isServerId(clinicId)
      ? (await branchOffers(clinicId)).$1
      : super.clinicOffers(clinicId);

  @override
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  }) async {
    if (!_isServerId(clinicId)) {
      return super.doctors(clinicId: clinicId, departmentId: departmentId);
    }
    final branch = await _branch(clinicId);
    return BranchMapper.doctors(
      branch,
      _lang[clinicId]!,
      baseUrl: _base,
      departmentId: departmentId,
    );
  }

  @override
  Future<Doctor> doctor({required String clinicId, required String id}) async {
    if (!_isServerId(clinicId)) return super.doctor(clinicId: clinicId, id: id);
    final branch = await _branch(clinicId);
    return BranchMapper.doctors(
      branch,
      _lang[clinicId]!,
      baseUrl: _base,
    ).firstWhere((d) => d.id == id);
  }

  @override
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  }) async {
    if (!_isServerId(clinicId)) {
      return super.slots(clinicId: clinicId, doctorId: doctorId, day: day);
    }
    final r = await _dio.get<Map<String, dynamic>>(
      '/branches/$clinicId/doctors/$doctorId/times',
      queryParameters: {'day': _isoDate(day)},
    );
    final slots = <TimeSlot>[];
    for (final t in r.data?['times'] as List? ?? const []) {
      final parts = '${t['time']}'.split(':');
      slots.add(
        TimeSlot(
          DateTime(
            day.year,
            day.month,
            day.day,
            int.parse(parts[0]),
            int.parse(parts[1]),
          ),
          booked: t['available'] != true,
        ),
      );
    }
    return slots..sort((a, b) => a.time.compareTo(b.time));
  }

  static String _isoDate(DateTime d) =>
      DateTime(d.year, d.month, d.day).toIso8601String().substring(0, 10);

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) {
    final branch = _raw[id];
    if (branch == null) return null;
    return (
      BranchMapper.clinic(branch, lang, baseUrl: _base),
      BranchMapper.offers(branch, lang),
    );
  }

  @override
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  }) {
    final branch = _raw[clinicId];
    if (branch == null) return null;
    return BranchMapper.doctors(
      branch,
      lang,
      baseUrl: _base,
      departmentId: departmentId,
    );
  }

  @override
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  }) => localizedDoctors(
    clinicId: clinicId,
    lang: lang,
  )?.where((d) => d.id == id).firstOrNull;
}
