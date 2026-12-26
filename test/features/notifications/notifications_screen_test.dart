import 'package:task_system_management_frontend/l10n/app_localizations_en.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/notifications/data/notifications_repository.dart';
import 'package:task_system_management_frontend/features/notifications/models/task_notification.dart';
import 'package:task_system_management_frontend/features/notifications/screens/notifications_screen.dart';
import 'package:task_system_management_frontend/features/notifications/state/notifications_controller.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';

void main() {
  testWidgets('shows loading, empty, and retryable error states', (
    tester,
  ) async {
    final loadCompleter = Completer<NotificationFeed>();
    final repository = _FakeNotificationsRepository()
      ..loadCompleter = loadCompleter;
    final controller = NotificationsController(repository);

    await tester.pumpWidget(_screen(controller));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loadCompleter.complete(
      const NotificationFeed(notifications: [], unreadCount: 0),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().noNotifications), findsOneWidget);

    repository.loadError = const ApiException('Service unavailable.');
    await controller.load();
    await tester.pumpAndSettle();
    expect(find.text('Service unavailable.'), findsOneWidget);

    repository.loadError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().noNotifications), findsOneWidget);
    controller.dispose();
  });

  testWidgets('marks unread notification and opens its task details', (
    tester,
  ) async {
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [_notification(id: 5, taskId: 42, isRead: false)],
        unreadCount: 1,
      ),
    );
    final controller = NotificationsController(repository);
    final taskRepository = _FakeTaskManagementRepository();

    await tester.pumpWidget(
      _screen(controller, taskManagementRepository: taskRepository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task status changed'));
    await tester.pumpAndSettle();

    expect(repository.markReadCalls, 1);
    expect(controller.state.notifications.single.isRead, isTrue);
    expect(controller.state.unreadCount, 0);
    expect(taskRepository.requestedTaskIds, [42]);
    controller.dispose();
  });

  testWidgets(
    'marks unread notification without navigating when task is null',
    (tester) async {
      final repository = _FakeNotificationsRepository(
        feed: NotificationFeed(
          notifications: [_notification(id: 6, taskId: null, isRead: false)],
          unreadCount: 1,
        ),
      );
      final controller = NotificationsController(repository);
      final taskRepository = _FakeTaskManagementRepository();

      await tester.pumpWidget(
        _screen(controller, taskManagementRepository: taskRepository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Task status changed'));
      await tester.pumpAndSettle();

      expect(controller.state.notifications.single.isRead, isTrue);
      expect(controller.state.unreadCount, 0);
      expect(taskRepository.requestedTaskIds, isEmpty);
      expect(find.text('Notifications'), findsOneWidget);
      controller.dispose();
    },
  );

  testWidgets('does not navigate or mark locally if marking read fails', (
    tester,
  ) async {
    final repository = _FakeNotificationsRepository(
      feed: NotificationFeed(
        notifications: [_notification(id: 7, taskId: 42, isRead: false)],
        unreadCount: 1,
      ),
    )..markReadError = const ApiException('Update failed.');
    final controller = NotificationsController(repository);
    final taskRepository = _FakeTaskManagementRepository();

    await tester.pumpWidget(
      _screen(controller, taskManagementRepository: taskRepository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task status changed'));
    await tester.pumpAndSettle();

    expect(controller.state.notifications.single.isRead, isFalse);
    expect(controller.state.unreadCount, 1);
    expect(taskRepository.requestedTaskIds, isEmpty);
    expect(find.text('Update failed.'), findsWidgets);
    controller.dispose();
  });
}

Widget _screen(
  NotificationsController controller, {
  _FakeTaskManagementRepository? taskManagementRepository,
}) {
  return localizedMaterialApp(
    home: NotificationsScreen(
      controller: controller,
      user: const AuthUser(
        id: 3,
        name: 'Employee',
        email: 'employee@example.test',
        role: AppRole.employee,
        department: null,
      ),
      taskManagementRepository:
          taskManagementRepository ?? _FakeTaskManagementRepository(),
      userManagementRepository: _FakeUserManagementRepository(),
      onLogout: () async {},
    ),
  );
}

TaskNotification _notification({
  required int id,
  required int? taskId,
  required bool isRead,
}) {
  return TaskNotification(
    id: id,
    userId: 3,
    taskId: taskId,
    type: 'task_status_changed',
    title: 'Task status changed',
    message: 'A task assigned to you was updated.',
    isRead: isRead,
    createdAt: DateTime.utc(2026, 12, 17, 10, 15),
  );
}

class _FakeNotificationsRepository extends Fake
    implements NotificationsRepository {
  _FakeNotificationsRepository({
    this.feed = const NotificationFeed(notifications: [], unreadCount: 0),
  });

  NotificationFeed feed;
  Object? loadError;
  Object? markReadError;
  Completer<NotificationFeed>? loadCompleter;
  int markReadCalls = 0;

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
    final notification = feed.notifications.firstWhere(
      (item) => item.id == notificationId,
    );
    return Future.value(notification.copyWith(isRead: true));
  }

  @override
  Future<int> markAllAsRead() async => feed.unreadCount;
}

class _FakeTaskManagementRepository extends Fake
    implements TaskManagementRepository {
  final List<int> requestedTaskIds = [];

  @override
  Future<TaskPage> getTasks({
    int page = 1,
    int perPage = 15,
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
    int? assignedTo,
    bool? overdue,
    String? sortBy,
    String? sortDirection,
  }) async => TaskPage(
    tasks: const [],
    currentPage: 1,
    lastPage: 1,
    perPage: perPage,
    total: 0,
  );

  @override
  Future<ManagedTask> getTask(int id) async {
    requestedTaskIds.add(id);
    return const ManagedTask(
      id: 42,
      title: 'Linked task',
      description: 'Task opened from a notification.',
      status: TaskStatus.pending,
      priority: TaskPriority.medium,
      createdBy: 1,
      departmentId: 1,
    );
  }

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => [];

  @override
  Future<List<TaskComment>> getComments(int taskId) async => [];

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async => [];
}

class _FakeUserManagementRepository extends Fake
    implements UserManagementRepository {}
