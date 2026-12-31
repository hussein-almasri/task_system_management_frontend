import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/screens/app_navigation_shell.dart';
import 'package:task_system_management_frontend/core/localization/locale_controller.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';
import 'package:task_system_management_frontend/features/dashboard/models/dashboard_activity.dart';
import 'package:task_system_management_frontend/features/departments/data/department_repository.dart';
import 'package:task_system_management_frontend/features/departments/models/department.dart';
import 'package:task_system_management_frontend/features/notifications/data/notifications_repository.dart';
import 'package:task_system_management_frontend/features/notifications/models/task_notification.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';

// Captures RenderFlex "overflowed by N pixels" messages from debugPrint.
// RenderFlex overflow does not throw an exception, so debugPrint is the only
// reliable way to assert that no label clipping/layout overflow occurs.
class _OverflowCapture {
  final List<String> messages = <String>[];
  void Function(String?, {int? wrapWidth})? _previous;

  void start() {
    _previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        messages.add(message);
      }
      _previous?.call(message, wrapWidth: wrapWidth);
    };
  }

  void stop() {
    debugPrint = _previous!;
  }
}

Future<_ShellHarness> _pumpShell(
  WidgetTester tester, {
  required Locale locale,
  required double width,
  required double height,
}) async {
  final capture = _OverflowCapture()..start();
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(capture.stop);

  await tester.pumpWidget(
    localizedMaterialApp(
      locale: locale,
      home: AppNavigationShell(
        user: _admin,
        adminDashboardRepository: _StubAdminDashboardRepository(),
        departmentRepository: _StubDepartmentRepository(),
        notificationsRepository: _StubNotificationsRepository(),
        taskManagementRepository: _StubTaskManagementRepository(),
        userManagementRepository: _StubUserManagementRepository(),
        reportsRepository: _StubReportsRepository(),
        onLogout: () async {},
        localeController: LocaleController(
          preferenceStore: MemoryLocalePreferenceStore(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _ShellHarness(capture);
}

class _ShellHarness {
  final _OverflowCapture capture;
  _ShellHarness(this.capture);

  List<String> get overflowMessages =>
      capture.messages.where((m) => m.contains('overflowed')).toList();
}

final _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

void main() {
  group('bottom navigation shell (English LTR)', () {
    testWidgets('no label overflow at 360dp LTR', (tester) async {
      final shell = await _pumpShell(
        tester,
        locale: const Locale('en'),
        width: 360,
        height: 800,
      );

      debugPrint('EN nav overflow messages: ${shell.overflowMessages}');

      // No RenderFlex overflow on the narrow English screen.
      expect(shell.overflowMessages, isEmpty);

      // All seven destination names remain present and readable.
      expect(find.text('Overview'), findsAtLeastNWidgets(1));
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Deleted Tasks'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.text('Archives'), findsOneWidget);
    });

    testWidgets('no label overflow at a wider phone width', (tester) async {
      final shell = await _pumpShell(
        tester,
        locale: const Locale('en'),
        width: 800,
        height: 1200,
      );

      debugPrint('EN wide nav overflow messages: ${shell.overflowMessages}');

      expect(shell.overflowMessages, isEmpty);
      expect(find.text('Deleted Tasks'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Archives'), findsOneWidget);
    });

    testWidgets('every icon and label stays inside its destination slot', (
      tester,
    ) async {
      // RenderFlex overflow messages cannot catch this bug: the label grows
      // inside a loose constraint and the icon+label group is simply centered,
      // so it paints above/below the bar without any overflow report. Assert
      // the painted geometry instead, in both locales.
      for (final locale in [const Locale('en'), const Locale('ar')]) {
        await _pumpShell(tester, locale: locale, width: 360, height: 800);

        final destinations = find.byType(AppNavigationDestination);
        expect(destinations, findsNWidgets(7), reason: '$locale');

        for (final element in destinations.evaluate()) {
          final destination = element.widget as AppNavigationDestination;
          final slot = tester.getRect(find.byWidget(element.widget));
          final icon = tester.getRect(
            find
                .descendant(
                  of: find.byWidget(element.widget),
                  matching: find.byType(Icon),
                )
                .first,
          );
          final label = tester.getRect(
            find.descendant(
              of: find.byWidget(element.widget),
              matching: find.text(destination.label),
            ),
          );

          expect(
            icon.top,
            greaterThanOrEqualTo(slot.top),
            reason:
                '$locale ${destination.label}: icon must stay inside the bar',
          );
          expect(
            label.bottom,
            lessThanOrEqualTo(slot.bottom),
            reason:
                '$locale ${destination.label}: label must stay inside the bar',
          );
          expect(
            label.height,
            lessThanOrEqualTo(40),
            reason:
                '$locale ${destination.label}: label is bounded to two lines',
          );
        }
      }
    });
  });

  group('bottom navigation shell (Arabic RTL)', () {
    testWidgets('no label overflow and unchanged at 360dp RTL', (
      tester,
    ) async {
      final shell = await _pumpShell(
        tester,
        locale: const Locale('ar'),
        width: 360,
        height: 800,
      );

      debugPrint('AR nav overflow messages: ${shell.overflowMessages}');

      // No RenderFlex overflow on the narrow Arabic screen.
      expect(shell.overflowMessages, isEmpty);

      // Arabic destination names remain present (layout unchanged).
      expect(find.text('نظرة عامة'), findsAtLeastNWidgets(1));
      expect(find.text('المهام'), findsOneWidget);
      expect(find.text('المهام المحذوفة'), findsOneWidget);
      expect(find.text('التقارير'), findsOneWidget);
      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.text('المزيد'), findsOneWidget);
      expect(find.text('الأرشيفات'), findsOneWidget);
    });
  });
}

class _StubAdminDashboardRepository implements AdminDashboardRepository {
  @override
  Future<int> fetchDepartmentCount() async => 0;

  @override
  Future<List<DashboardActivity>> fetchRecentActivities() async =>
      const <DashboardActivity>[];
}

class _StubDepartmentRepository implements DepartmentRepository {
  @override
  Future<List<Department>> getDepartments() async => const <Department>[];

  @override
  Future<Department> getDepartment(int id) async => throw UnimplementedError();

  @override
  Future<Department> createDepartment({
    required String name,
    required String? description,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Department> updateDepartment({
    required int id,
    required String name,
    required String? description,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteDepartment({required int id}) async =>
      throw UnimplementedError();
}

class _StubNotificationsRepository implements NotificationsRepository {
  @override
  Future<NotificationFeed> getNotifications() async =>
      const NotificationFeed(
        notifications: <TaskNotification>[],
        unreadCount: 0,
      );

  @override
  Future<TaskNotification> markAsRead(int notificationId) async =>
      throw UnimplementedError();

  @override
  Future<int> markAllAsRead() async => throw UnimplementedError();
}

class _StubReportsRepository implements ReportsRepository {
  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async =>
      throw const ApiException('Reports unavailable', statusCode: 500);
}

class _StubTaskManagementRepository implements TaskManagementRepository {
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
  }) async =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> getTask(int id) async => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async =>
      throw UnimplementedError();

  @override
  Future<List<TaskComment>> getComments(int taskId) async =>
      throw UnimplementedError();

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) async =>
      throw UnimplementedError();

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async =>
      throw UnimplementedError();

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) async =>
      throw UnimplementedError();

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) async => throw UnimplementedError();

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) async =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) async => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) async => throw UnimplementedError();
}

class _StubUserManagementRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> getUsers() async => const <ManagedUser>[];

  @override
  Future<ManagedUser> getUser(int id) async => throw UnimplementedError();

  @override
  Future<List<UserRoleOption>> getRoles() async => throw UnimplementedError();

  @override
  Future<List<UserDepartmentOption>> getDepartments() async =>
      throw UnimplementedError();

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) async =>
      throw UnimplementedError();
}
