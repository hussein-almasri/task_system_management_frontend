import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/notifications/models/task_notification.dart';

void main() {
  test('parses notification fields, unread status, and nullable task ID', () {
    final notification = TaskNotification.fromJson({
      'id': 12,
      'user_id': 4,
      'task_id': null,
      'type': 'task_assigned',
      'title': 'Task assigned',
      'message': 'A task was assigned to you.',
      'is_read': false,
      'created_at': '2026-12-17T10:15:46.000000Z',
    });

    expect(notification.id, 12);
    expect(notification.userId, 4);
    expect(notification.taskId, isNull);
    expect(notification.isRead, isFalse);
    expect(notification.createdAt, DateTime.parse('2026-12-17T10:15:46Z'));
  });

  test('parses a read notification with an associated task', () {
    final notification = TaskNotification.fromJson({
      'id': 13,
      'user_id': 4,
      'task_id': 22,
      'type': 'task_status_changed',
      'title': 'Task updated',
      'message': 'The task status changed.',
      'is_read': true,
      'created_at': null,
    });

    expect(notification.taskId, 22);
    expect(notification.isRead, isTrue);
    expect(notification.createdAt, isNull);
  });

  test('rejects invalid read and task ID values', () {
    final invalid = {
      'id': 12,
      'user_id': 4,
      'task_id': 'not-an-id',
      'type': 'task_assigned',
      'title': 'Task assigned',
      'message': 'A task was assigned to you.',
      'is_read': 0,
      'created_at': null,
    };

    expect(() => TaskNotification.fromJson(invalid), throwsFormatException);
  });
}
