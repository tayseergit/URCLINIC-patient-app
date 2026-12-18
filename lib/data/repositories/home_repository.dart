import 'package:dio/dio.dart';

import '../models/advert.dart';
import '../models/clinic.dart';
import '../models/offer.dart';
import '../utils/server_text.dart';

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
  HomeRepository(this._dio);

  final Dio _dio;

  // The server sends every text in both languages ({ar, en}). The response is
  // kept so a language switch re-maps it without a new request.
  Map<String, dynamic>? _data;
  List<Advert> _adverts = const [];
  List<Map<String, dynamic>> _strip = const [];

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

    _strip = await _stripBranches(adverts, data);
    _data = data;
    _adverts = adverts;
    return _build(lang);
  }

  /// The last response in [lang], with no request. Null before the first load.
  HomeRemote? localized(String lang) => _data == null ? null : _build(lang);

  HomeRemote _build(String lang) {
    final data = _data ?? const <String, dynamic>{};
    final adverts = _adverts;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final offers = <Offer>[];
    final clinics = <Clinic>[];

    for (final branch in data['branches'] as List? ?? const []) {
      final clinic = serverText(branch['clinicName'], lang);
      final name = serverText(branch['profile']?['name'], lang);
      String? offerLine; // First active offer, shown under the clinic.

      // Service id -> name, from this branch's departments.
      final serviceNames = <int, String>{
        for (final d in branch['profile']?['departments'] as List? ?? const [])
          for (final s in d['services'] as List? ?? const [])
            s['id'] as int: serverText(s['name'], lang),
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
          address: _nullIfEmpty(
            serverText(branch['profile']?['address'], lang),
          ),
          offerLine: offerLine,
          emergency: branch['emergencyOn'] == true,
          acceptsInsurance:
              (branch['insuranceIds'] as List? ?? const []).isNotEmpty,
          photoCount: (branch['insidePhotos'] as List? ?? const []).length,
        ),
      );
    }

    final mostSearched = [for (final b in _strip) _toStripClinic(b, lang)];

    return (
      adverts: adverts,
      offers: offers,
      clinics: clinics,
      mostSearched: mostSearched,
    );
  }

  static String? _nullIfEmpty(String v) => v.isEmpty ? null : v;

  /// Adverts only carry branchId: names come from the same response, or from
  /// GET /branches/{id} when the branch is not on the first page.
  Future<List<Map<String, dynamic>>> _stripBranches(
    List<Advert> adverts,
    Map<String, dynamic> data,
  ) async {
    final byId = {
      for (final b
          in (data['branches'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        b['id'] as int: b,
    };
    final branches = await Future.wait(
      adverts
          .where((a) => a.type == 'most_searched')
          .map((a) async => byId[a.branchId] ?? await _fetchBranch(a.branchId)),
    );
    return branches.nonNulls.toList();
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
    final name = serverText(b['profile']?['name'], lang);
    return Clinic(
      id: '${b['id']}',
      name: serverText(b['clinicName'], lang),
      branch: name.isEmpty ? null : name,
      emergency: b['emergencyOn'] == true,
      acceptsInsurance: (b['insuranceIds'] as List? ?? const []).isNotEmpty,
    );
  }
}
