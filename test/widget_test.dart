import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/app/my_app.dart';
import 'package:task_system_management_frontend/features/auth/data/auth_repository.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/state/auth_controller.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';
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
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

void main() {
  testWidgets(
    'login screen validates credentials and offers no role selector',
    (tester) async {
      final controller = AuthController(_TestAuthRepository());
      await tester.pumpWidget(
        MyApp(
          authController: controller,
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Role'), findsNothing);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email address.'), findsOneWidget);
    },
  );

  testWidgets('admin authentication opens the admin dashboard', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );

    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(2),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Amina Admin'), findsOneWidget);
    expect(find.text('Total departments'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('User Management'), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
    expect(
      find.text('Some dashboard statistics are not available yet.'),
      findsOneWidget,
    );
    expect(find.text('Not available yet'), findsNWidgets(2));
  });

  testWidgets('admin More opens User Management', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(2),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('User Management'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('User Management'));
    await tester.pumpAndSettle();

    expect(find.text('No users yet'), findsOneWidget);
    expect(find.text('Create a user to get started.'), findsOneWidget);
  });

  testWidgets('statistics stay in one balanced row on narrow screens', (
    tester,
  ) async {
    tester.view.physicalSize = const ui.Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(2),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    final usersTop = tester.getTopLeft(find.text('Total users')).dy;
    final departmentsTop = tester.getTopLeft(find.text('Total departments')).dy;
    final tasksTop = tester.getTopLeft(find.text('Total tasks')).dy;

    expect(departmentsTop, closeTo(usersTop, 1));
    expect(tasksTop, closeTo(usersTop, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard displays the empty departments state', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );

    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No departments are configured yet.'), findsOneWidget);
  });

  testWidgets('dashboard retry reloads data after an API error', (
    tester,
  ) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );

    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _RetryDashboardRepository(),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service unavailable.'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('expired dashboard session returns to sign in', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );

    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _FailingDashboardRepository(
          const ApiException('Unauthenticated.', statusCode: 401),
        ),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('admin More opens Department Management', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(2),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    final departmentEntry = find.text('Department Management');
    await tester.ensureVisible(departmentEntry);
    await tester.pumpAndSettle();
    await tester.tap(departmentEntry);
    await tester.pumpAndSettle();

    expect(find.text('No departments yet.'), findsOneWidget);
  });

  testWidgets('notification entry point is available to every role', (
    tester,
  ) async {
    for (final user in [
      _adminUser(),
      _departmentManagerUser(),
      _employeeUser(),
    ]) {
      final controller = AuthController(
        _TestAuthRepository(restoredUser: user),
      );
      await tester.pumpWidget(
        MyApp(
          key: ValueKey<AppRole>(user.role),
          authController: controller,
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(unreadCount: 2),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsWidgets, reason: user.role.label);
      expect(find.text('2'), findsOneWidget, reason: user.role.label);
      await tester.tap(find.text('Notifications').last);
      await tester.pumpAndSettle();
      expect(find.text('2 unread'), findsOneWidget, reason: user.role.label);
    }
  });

  testWidgets('reports entry point opens a report for every role', (
    tester,
  ) async {
    for (final user in [
      _adminUser(),
      _departmentManagerUser(),
      _employeeUser(),
    ]) {
      final controller = AuthController(
        _TestAuthRepository(restoredUser: user),
      );
      await tester.pumpWidget(
        MyApp(
          key: ValueKey<String>('reports-${user.role.apiName}'),
          authController: controller,
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      final entry = find.text('Reports').last;
      await tester.tap(entry);
      await tester.pumpAndSettle();

      expect(find.text('Total tasks'), findsOneWidget, reason: user.role.label);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('task search survives switching tabs', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _employeeUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search tasks by title'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'quarterly review');
    await tester.pump();
    await tester.tap(find.text('Reports').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Tasks').last);
    await tester.pumpAndSettle();

    expect(find.text('quarterly review'), findsOneWidget);
  });

  testWidgets('admin can sign out from More', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });
}

class _TestDepartmentRepository implements DepartmentRepository {
  @override
  Future<List<Department>> getDepartments() async => [];

  @override
  Future<Department> getDepartment(int id) => throw UnimplementedError();

  @override
  Future<Department> createDepartment({
    required String name,
    required String? description,
  }) => throw UnimplementedError();

  @override
  Future<Department> updateDepartment({
    required int id,
    required String name,
    required String? description,
  }) => throw UnimplementedError();
}

class _TestTaskRepository implements TaskManagementRepository {
  @override
  Future<List<ManagedTask>> getTasks() async => [];

  @override
  Future<ManagedTask> getTask(int id) => throw UnimplementedError();

  @override
  Future<List<TaskComment>> getComments(int taskId) =>
      throw UnimplementedError();

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) =>
      throw UnimplementedError();

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) =>
      throw UnimplementedError();

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();
}

AuthUser _adminUser() {
  return const AuthUser(
    id: 1,
    name: 'Amina Admin',
    email: 'amina@example.com',
    role: AppRole.admin,
    department: null,
  );
}

AuthUser _departmentManagerUser() {
  return const AuthUser(
    id: 2,
    name: 'Maya Manager',
    email: 'maya@example.com',
    role: AppRole.departmentManager,
    department: null,
  );
}

AuthUser _employeeUser() {
  return const AuthUser(
    id: 3,
    name: 'Elias Employee',
    email: 'elias@example.com',
    role: AppRole.employee,
    department: null,
  );
}

class _TestAuthRepository implements AuthRepository {
  _TestAuthRepository({this.restoredUser});

  final AuthUser? restoredUser;

  @override
  Future<AuthUser?> restoreSession() async => restoredUser;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

class _TestDashboardRepository implements AdminDashboardRepository {
  _TestDashboardRepository(this.departmentCount);

  final int departmentCount;

  @override
  Future<int> fetchDepartmentCount() async => departmentCount;
}

class _TestNotificationsRepository implements NotificationsRepository {
  _TestNotificationsRepository({this.unreadCount = 0});

  final int unreadCount;

  @override
  Future<NotificationFeed> getNotifications() async {
    return NotificationFeed(notifications: [], unreadCount: unreadCount);
  }

  @override
  Future<TaskNotification> markAsRead(int notificationId) {
    throw UnimplementedError();
  }

  @override
  Future<int> markAllAsRead() {
    throw UnimplementedError();
  }
}

class _TestReportsRepository implements ReportsRepository {
  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    return ReportsReport.fromResponse({
      'data': {
        'filters_applied': {
          'from': null,
          'to': null,
          'department_id': null,
          'employee_id': null,
          'status': null,
          'priority': null,
          'interval': 'day',
          'snapshot_range': 'all_time',
          'trend_from': '2026-12-01',
          'trend_to': '2026-12-30',
          'overdue_as_of': '2026-12-30',
          'timezone': 'UTC',
        },
        'generated_at': '2026-12-30T12:30:00+00:00',
        'overview': {
          'total_tasks': 1,
          'completed_tasks': 0,
          'pending_tasks': 1,
          'in_progress_tasks': 0,
          'on_hold_tasks': 0,
          'cancelled_tasks': 0,
          'overdue_tasks': 0,
        },
        'status_distribution': [
          {'status': 'pending', 'count': 1},
        ],
        'priority_distribution': [
          {'priority': 'low', 'count': 1},
        ],
        'completion_trend': [],
        'department_statistics': [],
        'employee_statistics': [],
      },
    });
  }
}

class _RetryDashboardRepository implements AdminDashboardRepository {
  int _calls = 0;

  @override
  Future<int> fetchDepartmentCount() async {
    _calls++;
    if (_calls == 1) {
      throw const ApiException('Service unavailable.', statusCode: 500);
    }
    return 4;
  }
}

class _FailingDashboardRepository implements AdminDashboardRepository {
  const _FailingDashboardRepository(this.error);

  final ApiException error;

  @override
  Future<int> fetchDepartmentCount() => Future<int>.error(error);
}

class _TestUserRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> getUsers() async => [];

  @override
  Future<ManagedUser> getUser(int id) {
    throw UnimplementedError();
  }

  @override
  Future<List<UserRoleOption>> getRoles() async => const [
    UserRoleOption(id: 1, name: 'admin'),
    UserRoleOption(id: 2, name: 'department_manager'),
    UserRoleOption(id: 3, name: 'employee'),
  ];

  @override
  Future<List<UserDepartmentOption>> getDepartments() async => const [
    UserDepartmentOption(id: 1, name: 'Operations'),
  ];

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) {
    throw UnimplementedError();
  }
}
