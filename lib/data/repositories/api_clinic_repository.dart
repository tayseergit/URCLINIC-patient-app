import 'package:dio/dio.dart';

import '../models/clinic.dart';
import '../models/offer.dart';
import '../utils/branch_mapper.dart';
import 'clinic_repository.dart';

/// Clinic page data from GET /branches/{id}. Doctors, slots, search and the
/// map are not connected yet and still come from the mock.
class ApiClinicRepository extends MockClinicRepository {
  ApiClinicRepository(this._dio);

  final Dio _dio;

  // The raw branch is kept so a language switch re-maps it with no request,
  // and so [clinic] and [branchOffers] share one request.
  final _raw = <String, Map<String, dynamic>>{};
  final _lang = <String, String>{};

  Future<void> _fetch(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
    _raw[id] = r.data ?? const {};
    _lang[id] = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
  }

  @override
  Future<Clinic> clinic(String id) async {
    await _fetch(id);
    return BranchMapper.clinic(
      _raw[id]!,
      _lang[id]!,
      baseUrl: _dio.options.baseUrl,
    );
  }

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async {
    if (!_raw.containsKey(clinicId)) await _fetch(clinicId);
    final offers = BranchMapper.offers(_raw[clinicId]!, _lang[clinicId]!);
    return (offers, offers.length);
  }

  @override
  Future<List<Offer>> clinicOffers(String clinicId) async =>
      (await branchOffers(clinicId)).$1;

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) {
    final branch = _raw[id];
    if (branch == null) return null;
    return (
      BranchMapper.clinic(branch, lang, baseUrl: _dio.options.baseUrl),
      BranchMapper.offers(branch, lang),
    );
  }
}
