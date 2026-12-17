import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/notifications/data/notifications_repository.dart';
import 'package:task_system_management_frontend/features/notifications/models/task_notification.dart';
import 'package:task_system_management_frontend/features/notifications/state/notifications_controller.dart';

void main() {
  test('loads notifications and unread count', () async {
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [_notification(8, isRead: false)],
        unreadCount: 2,
      ),
    );
    final controller = NotificationsController(repository);

    await controller.load();

    expect(controller.state.status, NotificationsStatus.loaded);
    expect(controller.state.notifications.single.id, 8);
    expect(controller.state.unreadCount, 2);
    controller.dispose();
  });

  test('keeps the loading state until the list request completes', () async {
    final completer = Completer<NotificationFeed>();
    final repository = _FakeNotificationsRepository()
      ..loadCompleter = completer;
    final controller = NotificationsController(repository);

    final load = controller.load();
    expect(controller.state.status, NotificationsStatus.loading);

    completer.complete(
      const NotificationFeed(notifications: [], unreadCount: 0),
    );
    await load;

    expect(controller.state.status, NotificationsStatus.loaded);
    controller.dispose();
  });

  test('records an API error and can retry', () async {
    final repository = _FakeNotificationsRepository()
      ..loadError = const ApiException('Service unavailable.');
    final controller = NotificationsController(repository);

    await controller.load();
    expect(controller.state.status, NotificationsStatus.error);
    expect(controller.state.errorMessage, 'Service unavailable.');

    repository.loadError = null;
    await controller.load();
    expect(controller.state.status, NotificationsStatus.loaded);
    controller.dispose();
  });

  test('does not mark a notification locally when the API fails', () async {
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [_notification(8, isRead: false)],
        unreadCount: 1,
      ),
    )..markReadError = const ApiException('Could not update notification.');
    final controller = NotificationsController(repository);
    await controller.load();

    final success = await controller.markAsRead(8);

    expect(success, isFalse);
    expect(controller.state.notifications.single.isRead, isFalse);
    expect(controller.state.unreadCount, 1);
    expect(controller.state.actionError, 'Could not update notification.');
    controller.dispose();
  });

  test('prevents duplicate mark-read requests for rapid taps', () async {
    final completer = Completer<TaskNotification>();
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [_notification(8, isRead: false)],
        unreadCount: 1,
      ),
    )..markReadCompleter = completer;
    final controller = NotificationsController(repository);
    await controller.load();

    final firstRequest = controller.markAsRead(8);
    final secondResult = await controller.markAsRead(8);
    completer.complete(_notification(8, isRead: true));
    final firstResult = await firstRequest;

    expect(firstResult, isTrue);
    expect(secondResult, isFalse);
    expect(repository.markReadCalls, 1);
    expect(controller.state.unreadCount, 0);
    controller.dispose();
  });

  test('marks all read only after success and avoids no-op requests', () async {
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [
          _notification(8, isRead: false),
          _notification(9, isRead: true),
        ],
        unreadCount: 1,
      ),
    );
    final controller = NotificationsController(repository);
    await controller.load();

    final completer = Completer<int>();
    repository.markAllCompleter = completer;
    final action = controller.markAllAsRead();
    expect(controller.state.unreadCount, 1);
    expect(controller.state.notifications.first.isRead, isFalse);

    completer.complete(1);
    expect(await action, isTrue);
    expect(controller.state.unreadCount, 0);
    expect(controller.state.notifications.every((item) => item.isRead), isTrue);

    await controller.markAllAsRead();
    expect(repository.markAllCalls, 1);
    controller.dispose();
  });
}

TaskNotification _notification(int id, {required bool isRead}) {
  return TaskNotification(
    id: id,
    userId: 3,
    taskId: null,
    type: 'task_assigned',
    title: 'Task assigned',
    message: 'A task was assigned to you.',
    isRead: isRead,
    createdAt: DateTime.utc(2026, 12, 17),
  );
}

class _FakeNotificationsRepository implements NotificationsRepository {
  _FakeNotificationsRepository({
    this.feed = const NotificationFeed(notifications: [], unreadCount: 0),
  });

  NotificationFeed feed;
  Object? loadError;
  Object? markReadError;
  Object? markAllError;
  Completer<NotificationFeed>? loadCompleter;
  Completer<TaskNotification>? markReadCompleter;
  Completer<int>? markAllCompleter;
  int markReadCalls = 0;
  int markAllCalls = 0;

  @override
  Future<NotificationFeed> getNotifications() {
    if (loadError != null) {
      return Future.error(loadError!);
    }
    return loadCompleter?.future ?? Future.value(feed);
  }

  @override
  Future<TaskNotification> markAsRead(int notificationId) {
    markReadCalls++;
    if (markReadError != null) {
      return Future.error(markReadError!);
    }
    return markReadCompleter?.future ??
        Future.value(
          feed.notifications
              .firstWhere((notification) => notification.id == notificationId)
              .copyWith(isRead: true),
        );
  }

  @override
  Future<int> markAllAsRead() {
    markAllCalls++;
    if (markAllError != null) {
      return Future.error(markAllError!);
    }
    return markAllCompleter?.future ?? Future.value(feed.unreadCount);
  }
}
