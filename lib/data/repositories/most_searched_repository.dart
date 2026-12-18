import 'package:dio/dio.dart';

import '../models/clinic.dart';

/// "الأكثر بحثاً" on home: branches advertised with type `most_searched`.
/// Adverts only carry branchId, so names come from the same /branches
/// response, or from GET /branches/{id} when the branch is not on page 1.
class MostSearchedRepository {
  const MostSearchedRepository(this._dio);

  final Dio _dio;

  Future<List<Clinic>> fetch() async {
    final r = await _dio.get<Map<String, dynamic>>('/branches');
    final data = r.data ?? const {};
    final lang = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';

    final byId = {
      for (final b
          in (data['branches'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        b['id'] as int: b,
    };

    final adverts =
        (data['adverts'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .where((a) => a['type'] == 'most_searched')
            .toList()
          ..sort((a, b) => (a['slot'] as int).compareTo(b['slot'] as int));

    final clinics = await Future.wait(
      adverts.map((a) async {
        final id = a['branchId'] as int;
        final branch = byId[id] ?? await _fetchBranch(id);
        return branch == null ? null : _toClinic(branch, lang);
      }),
    );
    return clinics.nonNulls.toList();
  }

  Future<Map<String, dynamic>?> _fetchBranch(int id) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
      return r.data;
    } on DioException {
      return null;
    }
  }

  Clinic _toClinic(Map<String, dynamic> b, String lang) {
    final name = b['profile']?['name']?[lang] as String? ?? '';
    return Clinic(
      id: '${b['id']}',
      name: b['clinicName']?[lang] as String? ?? '',
      branch: name.isEmpty ? null : name,
      emergency: b['emergencyOn'] == true,
      acceptsInsurance: (b['insuranceIds'] as List? ?? const []).isNotEmpty,
    );
  }
}
