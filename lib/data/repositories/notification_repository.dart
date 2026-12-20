import '../mock/mock_data.dart';
import '../models/app_notification.dart';

abstract interface class NotificationRepository {
  /// GET /notifications?page=. Page 1 starts a new list.
  Future<NotificationsPage> list({int page = 1});

  /// The pages already loaded, in [lang], with no request. Null before the
  /// first load.
  List<AppNotification>? localized(String lang);

  /// POST /notifications/{id}/seen.
  Future<void> markSeen(int id);

  /// Marks every id in [ids] as seen. Throws if any of them failed.
  Future<void> markAllSeen(Iterable<int> ids);
}

class MockNotificationRepository implements NotificationRepository {
  var _items = MockData.notifications;

  @override
  Future<NotificationsPage> list({int page = 1}) async =>
      NotificationsPage(items: _items, page: 1, lastPage: 1);

  @override
  List<AppNotification>? localized(String lang) => _items;

  @override
  Future<void> markSeen(int id) async {
    _items = [
      for (final n in _items) n.id == id ? n.copyWith(read: true) : n,
    ];
  }

  @override
  Future<void> markAllSeen(Iterable<int> ids) async {
    _items = [for (final n in _items) n.copyWith(read: true)];
  }
}
