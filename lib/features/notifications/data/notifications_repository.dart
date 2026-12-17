import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/task_notification.dart';

abstract interface class NotificationsRepository {
  Future<NotificationFeed> getNotifications();
  Future<TaskNotification> markAsRead(int notificationId);
  Future<int> markAllAsRead();
}

class LaravelNotificationsRepository implements NotificationsRepository {
  LaravelNotificationsRepository(this._api);

  final ApiRequester _api;

  @override
  Future<NotificationFeed> getNotifications() async {
    final response = await _api.get(ApiEndpoints.notifications);
    return NotificationFeed.fromJson(response.data);
  }

  @override
  Future<TaskNotification> markAsRead(int notificationId) async {
    final response = await _api.patch(
      ApiEndpoints.notificationRead(notificationId),
    );
    final notification = TaskNotification.fromJson(
      _readResource(response.data, 'notification'),
    );
    if (notification.id != notificationId || !notification.isRead) {
      throw const FormatException(
        'The notification read response did not contain the updated notification.',
      );
    }
    return notification;
  }

  @override
  Future<int> markAllAsRead() async {
    final response = await _api.patch(ApiEndpoints.notificationsReadAll);
    final data = response.data;
    if (data is! Map || data['message'] is! String) {
      throw const FormatException(
        'The mark-all-read response did not contain a message and update count.',
      );
    }
    return _readInt(data['updated_count'], 'notifications.updated_count');
  }

  static Map<String, dynamic> _readResource(Object? response, String name) {
    if (response is! Map || response['data'] is! Map) {
      throw FormatException(
        'The $name response did not contain a data resource.',
      );
    }
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  static int _readInt(Object? value, String field) {
    if (value is int) {
      return value;
    }
    if (value is num && value == value.toInt()) {
      return value.toInt();
    }
    throw FormatException('The response contains an invalid $field.');
  }
}
