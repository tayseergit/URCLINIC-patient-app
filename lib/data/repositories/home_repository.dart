import 'package:dio/dio.dart';

import '../models/advert.dart';
import '../models/clinic.dart';
import '../models/offer.dart';

/// Everything the home screen shows, from a single GET /branches.
typedef HomeRemote = ({
  List<Advert> adverts,
  List<Offer> offers,
  List<Clinic> clinics,
  List<Clinic> mostSearched,
});

/// Home screen data from GET /branches: adverts, offers, clinics and the
/// "الأكثر بحثاً" strip (adverts of type `most_searched`).
class HomeRepository {
  const HomeRepository(this._dio);

  final Dio _dio;

  Future<HomeRemote> fetchHome() async {
    // Assumes the Dio baseUrl already ends with /v1.
    final response = await _dio.get<Map<String, dynamic>>('/branches');
    final data = response.data ?? const {};
    final lang = response.requestOptions.headers['X-Locale'] == 'en'
        ? 'en'
        : 'ar';

    final adverts =
        (data['adverts'] as List? ?? const [])
            .map(
              (e) => Advert.fromJson(
                e as Map<String, dynamic>,
                _dio.options.baseUrl,
              ),
            )
            .toList()
          ..sort((a, b) => a.slot.compareTo(b.slot));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final offers = <Offer>[];
    final clinics = <Clinic>[];

    for (final branch in data['branches'] as List? ?? const []) {
      final clinic = branch['clinicName']?[lang] as String? ?? '';
      final name = branch['profile']?['name']?[lang] as String? ?? '';
      String? offerLine; // First active offer, shown under the clinic.

      // Service id -> name, from this branch's departments.
      final serviceNames = <int, String>{
        for (final d in branch['profile']?['departments'] as List? ?? const [])
          for (final s in d['services'] as List? ?? const [])
            s['id'] as int: s['name']?[lang] as String? ?? '',
      };

      for (final o in branch['offers'] as List? ?? const []) {
        final end = DateTime.parse(o['to'] as String);
        // A non-null `paused` is treated as a paused offer.
        if (o['paused'] != null || end.isBefore(today)) continue;

        final services = [
          for (final id in o['serviceIds'] as List? ?? const [])
            if (serviceNames[id]?.isNotEmpty ?? false) serviceNames[id]!,
        ].join(lang == 'ar' ? '، ' : ', ');
        final text = o['text'] as String? ?? '';
        final title = text.isNotEmpty ? text : services;
        final percent = o['discount'] as int;
        offerLine ??= lang == 'ar'
            ? 'خصم $percent٪${title.isEmpty ? '' : ' على $title'}'
            : '$percent% off${title.isEmpty ? '' : ' on $title'}';

        offers.add(
          Offer(
            id: '${o['id']}',
            percent: percent,
            title: title.isNotEmpty
                ? title
                : (lang == 'ar' ? 'عرض خاص' : 'Special offer'),
            clinicId: '${branch['id']}',
            clinicLabel: name.isEmpty ? clinic : '$clinic – $name',
            startDate: DateTime.tryParse(o['from'] as String? ?? ''),
            endDate: end,
          ),
        );
      }

      clinics.add(
        Clinic(
          id: '${branch['id']}',
          name: clinic,
          branch: name.isEmpty ? null : name,
          address: branch['profile']?['address']?[lang] as String?,
          offerLine: offerLine,
          emergency: branch['emergencyOn'] == true,
          acceptsInsurance:
              (branch['insuranceIds'] as List? ?? const []).isNotEmpty,
          photoCount: (branch['insidePhotos'] as List? ?? const []).length,
        ),
      );
    }

    final mostSearched = await _mostSearched(adverts, data, lang);

    return (
      adverts: adverts,
      offers: offers,
      clinics: clinics,
      mostSearched: mostSearched,
    );
  }

  /// Adverts only carry branchId: names come from the same response, or from
  /// GET /branches/{id} when the branch is not on the first page.
  Future<List<Clinic>> _mostSearched(
    List<Advert> adverts,
    Map<String, dynamic> data,
    String lang,
  ) async {
    final byId = {
      for (final b
          in (data['branches'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        b['id'] as int: b,
    };
    final clinics = await Future.wait(
      adverts.where((a) => a.type == 'most_searched').map((a) async {
        final branch = byId[a.branchId] ?? await _fetchBranch(a.branchId);
        return branch == null ? null : _toStripClinic(branch, lang);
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

  Clinic _toStripClinic(Map<String, dynamic> b, String lang) {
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
