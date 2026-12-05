import '../mock/mock_data.dart';
import '../models/app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> list();
  Future<void> markAllRead();
}

class MockNotificationRepository implements NotificationRepository {
  var _items = MockData.notifications;

  @override
  Future<List<AppNotification>> list() async => _items;

  @override
  Future<void> markAllRead() async {
    _items = [for (final n in _items) n.copyWith(read: true)];
  }
}
