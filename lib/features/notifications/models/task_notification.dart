class TaskNotification {
  const TaskNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    this.taskId,
    this.createdAt,
  });

  final int id;
  final int userId;
  final int? taskId;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final DateTime? createdAt;

  TaskNotification copyWith({bool? isRead}) {
    return TaskNotification(
      id: id,
      userId: userId,
      taskId: taskId,
      type: type,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory TaskNotification.fromJson(Map<String, dynamic> json) {
    return TaskNotification(
      id: _readInt(json['id'], 'notification.id'),
      userId: _readInt(json['user_id'], 'notification.user_id'),
      taskId: _readOptionalInt(json['task_id'], 'notification.task_id'),
      type: _readString(json['type'], 'notification.type'),
      title: _readString(json['title'], 'notification.title'),
      message: _readString(json['message'], 'notification.message'),
      isRead: _readBool(json['is_read'], 'notification.is_read'),
      createdAt: _readDateTime(json['created_at'], 'notification.created_at'),
    );
  }
}

class NotificationFeed {
  const NotificationFeed({
    required this.notifications,
    required this.unreadCount,
  });

  final List<TaskNotification> notifications;
  final int unreadCount;

  factory NotificationFeed.fromJson(Object? value) {
    if (value is! Map || value['data'] is! List || value['meta'] is! Map) {
      throw const FormatException(
        'The notifications response did not contain data and metadata.',
      );
    }

    final items = value['data'] as List;
    final metadata = value['meta'] as Map;
    final notifications = items
        .map((item) {
          if (item is! Map) {
            throw const FormatException(
              'The notifications response contains an invalid item.',
            );
          }

          return TaskNotification.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);

    return NotificationFeed(
      notifications: notifications,
      unreadCount: _readInt(
        metadata['unread_count'],
        'notifications.meta.unread_count',
      ),
    );
  }
}

int _readInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('The response contains an invalid $field.');
}

int? _readOptionalInt(Object? value, String field) {
  return value == null ? null : _readInt(value, field);
}

String _readString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
}

bool _readBool(Object? value, String field) {
  if (value is bool) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
}

DateTime? _readDateTime(Object? value, String field) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    final dateTime = DateTime.tryParse(value);
    if (dateTime != null) {
      return dateTime;
    }
  }
  throw FormatException('The response contains an invalid $field.');
}
