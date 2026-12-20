import 'package:dio/dio.dart';

import '../models/advert.dart';
import '../models/clinic.dart';
import '../models/offer.dart';
import '../utils/branch_mapper.dart';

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
    // Assumes the Dio baseUrl already ends with /v1. Every page is loaded so
    // the home filters see all the branches, not only the first page.
    final first = await _page(1);
    final data = {...first.data};
    final branches = [...first.branches];
    final total = first.data['total'] as int? ?? branches.length;
    for (var page = 2; page <= _maxPages && branches.length < total; page++) {
      final next = await _page(page);
      if (next.branches.isEmpty) break;
      branches.addAll(next.branches);
    }
    data['branches'] = branches;
    final lang = first.lang;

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

  /// Safety stop so a wrong `total` can never loop forever.
  static const _maxPages = 50;

  Future<({Map<String, dynamic> data, List<dynamic> branches, String lang})>
  _page(int page) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/branches',
      queryParameters: {'page': page},
    );
    final data = r.data ?? const <String, dynamic>{};
    return (
      data: data,
      branches: data['branches'] as List? ?? const [],
      lang: r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar',
    );
  }

  /// The last response in [lang], with no request. Null before the first load.
  HomeRemote? localized(String lang) => _data == null ? null : _build(lang);

  HomeRemote _build(String lang) {
    final data = _data ?? const <String, dynamic>{};
    final adverts = _adverts;

    final clinics = <Clinic>[];
    final offers = <Offer>[];

    for (final branch in data['branches'] as List? ?? const []) {
      final map = branch as Map<String, dynamic>;
      offers.addAll(BranchMapper.offers(map, lang));
      clinics.add(
        BranchMapper.clinic(map, lang, baseUrl: _dio.options.baseUrl),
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

  Clinic _toStripClinic(Map<String, dynamic> b, String lang) =>
      BranchMapper.clinic(b, lang, baseUrl: _dio.options.baseUrl);
}
