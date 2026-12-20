import 'package:dio/dio.dart';

import '../models/app_notification.dart';
import '../utils/notification_mapper.dart';
import 'notification_repository.dart';

/// Notifications from the API.
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._dio);

  final Dio _dio;

  // Raw items of the loaded pages, kept so a language switch re-maps them
  // without a new request.
  final _raw = <Map<String, dynamic>>[];
  var _lang = 'ar';

  @override
  Future<NotificationsPage> list({int page = 1}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {'page': page},
    );
    final d = r.data ?? const {};
    _lang = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
    final fresh = (d['data'] as List? ?? const []).cast<Map<String, dynamic>>();

    if (page == 1) _raw.clear();
    _raw.addAll(fresh);

    return NotificationsPage(
      items: [for (final n in fresh) NotificationMapper.map(n, _lang)],
      page: d['current_page'] as int? ?? page,
      lastPage: d['last_page'] as int? ?? page,
    );
  }

  @override
  List<AppNotification>? localized(String lang) => _raw.isEmpty
      ? null
      : [for (final n in _raw) NotificationMapper.map(n, lang)];

  @override
  Future<void> markSeen(int id) async {
    await _dio.post<void>('/notifications/$id/seen');
    for (final n in _raw) {
      if (n['id'] == id) n['seen'] = true;
    }
  }

  /// TEMPORARY: the API has no "mark all" endpoint (requested in
  /// BACKEND_REQUESTS.md), so one request per unread item. Replace this body
  /// with the single call once it exists.
  @override
  Future<void> markAllSeen(Iterable<int> ids) async {
    Object? failure;
    await Future.wait([
      for (final id in ids)
        markSeen(id).catchError((Object e) {
          failure = e;
        }),
    ]);
    if (failure != null) throw failure!;
  }
}
