import 'package:task_system_management_frontend/l10n/app_localizations_en.dart';

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/localization/locale_controller.dart';
import 'package:task_system_management_frontend/app/my_app.dart';
import 'package:task_system_management_frontend/features/auth/data/auth_repository.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/screens/app_navigation_shell.dart';
import 'package:task_system_management_frontend/features/auth/state/auth_controller.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';
import 'package:task_system_management_frontend/features/dashboard/models/dashboard_activity.dart';
import 'package:task_system_management_frontend/features/dashboard/widgets/dashboard_presentation.dart';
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
import 'package:task_system_management_frontend/features/tasks/screens/task_form_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

import 'features/reports/reports_test_data.dart' as report_data;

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

  testWidgets('admin authentication opens the company dashboard', (
    tester,
  ) async {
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
    expect(find.text('Welcome, Amina Admin'), findsOneWidget);
    expect(find.textContaining('Administrator'), findsOneWidget);
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('Departments'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text(AppLocalizationsEn().priorityLabel), findsOneWidget);
    expect(find.text('Operations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manager and employee receive their scoped dashboard content', (
    tester,
  ) async {
    for (final user in [_departmentManagerUser(), _employeeUser()]) {
      await tester.pumpWidget(
        MyApp(
          key: ValueKey<AppRole>(user.role),
          authController: AuthController(
            _TestAuthRepository(restoredUser: user),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome, ${user.name}'), findsOneWidget);
      if (user.role == AppRole.departmentManager) {
        expect(find.text('Department tasks'), findsWidgets);
        expect(find.text('Team assignments'), findsOneWidget);
        expect(find.text('Morgan Employee'), findsOneWidget);
        expect(find.textContaining('5 assigned'), findsOneWidget);
        expect(find.text('Manage users'), findsNothing);
        expect(find.text('Manage departments'), findsNothing);
      } else {
        expect(find.text('Assigned tasks'), findsOneWidget);
        expect(find.text('My tasks'), findsOneWidget);
        expect(find.text('Company-wide overview'), findsNothing);
        expect(find.text('Team assignments'), findsNothing);
        expect(find.text('Operations'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('employee dashboard shows upcoming tasks section', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 25, 10, 0);
    final day2 = DateTime(2026, 12, 26, 14, 30);
    final upcomingTasks = [
      _dashboardTask(
        id: 101,
        title: 'Review release notes',
        priority: TaskPriority.high,
        dueDate: today,
      ),
      _dashboardTask(
        id: 102,
        title: 'Update documentation',
        priority: TaskPriority.medium,
        dueDate: day2,
      ),
    ];

    await tester.pumpWidget(
      MyApp(
        key: ValueKey<AppRole>(AppRole.employee),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _PreviewTaskRepository(
          tasks: [],
          upcomingTasks: upcomingTasks,
        ),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upcoming tasks'), findsOneWidget);
    expect(find.text('Review release notes'), findsOneWidget);
    expect(find.text('Update documentation'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('employee dashboard shows upcoming tasks empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        key: ValueKey<AppRole>(AppRole.employee),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _PreviewTaskRepository(
          tasks: [],
          upcomingTasks: const [],
        ),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No upcoming tasks'), findsOneWidget);
    expect(find.text('Review release notes'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin dashboard does not show upcoming tasks section', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        key: ValueKey<AppRole>(AppRole.admin),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _adminUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _PreviewTaskRepository(
          tasks: [],
          upcomingTasks: const [],
        ),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upcoming tasks'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task details navigation from upcoming tasks', (
    tester,
  ) async {
    tester.view.physicalSize = const ui.Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final upcomingTask = _dashboardTask(
      id: 201,
      title: 'Prepare quarterly review',
      priority: TaskPriority.urgent,
      dueDate: DateTime(2026, 12, 26, 9, 0),
    );

    await tester.pumpWidget(
      MyApp(
        key: ValueKey<AppRole>(AppRole.employee),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _PreviewTaskRepository(
          tasks: [],
          upcomingTasks: [upcomingTask],
        ),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prepare quarterly review'), findsOneWidget);
    await tester.tap(find.text('Prepare quarterly review').last);
    await tester.pumpAndSettle();

    expect(find.text('Task details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic dashboard shows upcoming tasks in RTL', (
    tester,
  ) async {
    final upcomingTask = _dashboardTask(
      id: 301,
      title: 'مراجعة النسخة',
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 12, 25, 10, 0),
    );
    final localeController = LocaleController(
      preferenceStore: MemoryLocalePreferenceStore(),
      deviceLocale: const Locale('ar'),
    );

    await tester.pumpWidget(
      MyApp(
        key: ValueKey<AppRole>(AppRole.employee),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        localeController: localeController,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _PreviewTaskRepository(
          tasks: [],
          upcomingTasks: [upcomingTask],
        ),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المهام القادمة'), findsOneWidget);
    expect(find.text('مراجعة النسخة'), findsOneWidget);
    expect(find.text('عالية'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

  testWidgets('dashboard KPI cards adapt on narrow screens', (tester) async {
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
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('In progress'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('employee dashboard and five navigation tabs fit phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const ui.Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Elias Employee'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(AppNavigationDestination), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('employee preview prioritizes overdue tasks and opens details', (
    tester,
  ) async {
    final overdue = _dashboardTask(
      id: 11,
      title: 'Past due task',
      priority: TaskPriority.high,
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    );
    final upcoming = _dashboardTask(
      id: 12,
      title: 'Upcoming task',
      priority: TaskPriority.urgent,
      dueDate: DateTime.now().add(const Duration(days: 3)),
    );
    final taskRepository = _PreviewTaskRepository(tasks: [upcoming, overdue]);
    await tester.pumpWidget(
      MyApp(
        authController: AuthController(
          _TestAuthRepository(restoredUser: _employeeUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: taskRepository,
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Overdue'), findsOneWidget);
    expect(find.textContaining('Due in 3 days'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Past due task')).dy,
      lessThan(tester.getTopLeft(find.text('Upcoming task')).dy),
    );
    await tester.ensureVisible(find.text('Past due task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Past due task'));
    await tester.pumpAndSettle();
    expect(find.text('Task details'), findsOneWidget);
    expect(find.text('Past due task'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('dashboard displays the empty department report state', (
    tester,
  ) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _EmptyDepartmentsReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizationsEn().noDepartmentStatistics),
      findsOneWidget,
    );
  });
  testWidgets('dashboard retries after a reports API error', (tester) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _RetryReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reports temporarily unavailable.'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Total tasks'), findsOneWidget);
  });
  testWidgets('expired dashboard report session returns to sign in', (
    tester,
  ) async {
    final controller = AuthController(
      _TestAuthRepository(restoredUser: _adminUser()),
    );
    await tester.pumpWidget(
      MyApp(
        authController: controller,
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _FailingReportsRepository(
          const ApiException('Unauthenticated.', statusCode: 401),
        ),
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
      expect(find.byType(Badge), findsOneWidget, reason: user.role.label);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('2')),
        findsOneWidget,
        reason: user.role.label,
      );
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
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('My Tasks').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Search tasks by title'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'quarterly review');
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Reports').last);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('My Tasks').last);
    await tester.pump(const Duration(seconds: 1));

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

  testWidgets(
    'Arabic dashboards use RTL for every role and switching keeps the session',
    (tester) async {
      for (final user in [
        _adminUser(),
        _departmentManagerUser(),
        _employeeUser(),
      ]) {
        final authController = AuthController(
          _TestAuthRepository(restoredUser: user),
        );
        final localeController = LocaleController(
          preferenceStore: MemoryLocalePreferenceStore(),
          deviceLocale: const Locale('ar'),
        );
        await tester.pumpWidget(
          MyApp(
            key: ValueKey('localized-${user.role}'),
            authController: authController,
            localeController: localeController,
            adminDashboardRepository: _TestDashboardRepository(0),
            departmentRepository: _TestDepartmentRepository(),
            notificationsRepository: _TestNotificationsRepository(),
            reportsRepository: _TestReportsRepository(),
            taskManagementRepository: _TestTaskRepository(),
            userManagementRepository: _TestUserRepository(),
          ),
        );
        await tester.pumpAndSettle();

        final overview = find.text('نظرة عامة').first;
        expect(overview, findsOneWidget);
        expect(Directionality.of(tester.element(overview)), TextDirection.rtl);
        expect(authController.state.status, AuthStatus.authenticated);

        if (user.role == AppRole.admin) {
          await tester.tap(find.text('المزيد').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('الملف الشخصي'));
        } else {
          await tester.tap(find.text('الملف الشخصي').last);
        }
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButton<Locale>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('English').last);
        await tester.pumpAndSettle();

        expect(localeController.locale, const Locale('en'));
        expect(authController.state.status, AuthStatus.authenticated);
        expect(authController.state.user?.id, user.id);
        if (user.role == AppRole.admin) {
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        expect(find.text('Overview').first, findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text('Overview').first)),
          TextDirection.ltr,
        );
      }
    },
  );

  testWidgets('admin dashboard keeps every original section and action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        key: const ValueKey<String>('admin-preservation'),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _adminUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    // Welcome and statistics.
    expect(find.text('Welcome, Amina Admin'), findsOneWidget);
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('In progress'), findsWidgets);
    expect(find.text('Overdue'), findsOneWidget);

    // Original sections.
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Departments'), findsOneWidget);
    expect(
      find.text('Task totals and completion across the company'),
      findsOneWidget,
    );
    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);

    // Original quick actions.
    expect(find.text('Create task'), findsWidgets);
    expect(find.text('Manage users'), findsOneWidget);
    expect(find.text('Manage departments'), findsOneWidget);
    expect(find.text('View reports'), findsOneWidget);

    // Admin does not show other roles' sections.
    expect(find.text('Team assignments'), findsNothing);
    expect(find.text('My tasks'), findsNothing);
    expect(find.text('Upcoming tasks'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'manager dashboard keeps department-scoped sections and no admin content',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('manager-preservation'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: _departmentManagerUser()),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      // Welcome, statistics and manager sections.
      expect(find.text('Welcome, Maya Manager'), findsOneWidget);
      expect(find.text('Department tasks'), findsWidgets);
      expect(find.text('Department task status'), findsOneWidget);
      expect(find.text('Department task priority'), findsOneWidget);
      expect(find.text('Team assignments'), findsOneWidget);
      expect(find.text('Morgan Employee'), findsOneWidget);
      expect(find.textContaining('5 assigned'), findsOneWidget);
      expect(find.text('Quick actions'), findsOneWidget);
      expect(find.text('Create task'), findsWidgets);
      expect(find.text('View reports'), findsOneWidget);

      // Department scope: no company-wide or admin-only content.
      expect(find.text('Total tasks'), findsNothing);
      expect(find.text('Company-wide overview'), findsNothing);
      expect(find.text('Manage users'), findsNothing);
      expect(find.text('Manage departments'), findsNothing);
      expect(find.text('My tasks'), findsNothing);
      expect(find.text('Upcoming tasks'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'employee dashboard keeps task previews and no unauthorized actions',
    (tester) async {
      final assigned = _dashboardTask(
        id: 41,
        title: 'Draft sprint report',
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      final upcoming = _dashboardTask(
        id: 42,
        title: 'Prepare quarterly review',
        priority: TaskPriority.urgent,
        dueDate: DateTime.now().add(const Duration(days: 2)),
      );
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('employee-preservation'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: _employeeUser()),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _PreviewTaskRepository(
            tasks: [assigned],
            upcomingTasks: [upcoming],
          ),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      // Welcome, statistics and employee sections.
      expect(find.text('Welcome, Elias Employee'), findsOneWidget);
      expect(find.text('Assigned tasks'), findsOneWidget);
      expect(find.text('My tasks'), findsOneWidget);
      expect(find.text('Draft sprint report'), findsOneWidget);
      expect(find.text('Upcoming tasks'), findsOneWidget);
      expect(find.text('Prepare quarterly review'), findsOneWidget);
      expect(find.text('View all tasks'), findsWidgets);
      expect(find.text('Quick actions'), findsOneWidget);
      expect(find.text('Open my tasks'), findsOneWidget);
      expect(find.text('View reports'), findsOneWidget);

      // No admin/manager-only sections or unauthorized actions.
      expect(find.text('Team assignments'), findsNothing);
      expect(find.text('Departments'), findsNothing);
      expect(find.text('Manage users'), findsNothing);
      expect(find.text('Manage departments'), findsNothing);
      expect(find.text('Company-wide overview'), findsNothing);
      expect(find.text('Create task'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'admin dashboard quick actions keep their existing destinations',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('admin-actions'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: _adminUser()),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Manage users'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage users'));
      await tester.pumpAndSettle();
      expect(find.text('No users yet'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Manage departments'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage departments'));
      await tester.pumpAndSettle();
      expect(find.text('No departments yet.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('View reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View reports'));
      await tester.pumpAndSettle();
      expect(find.text('Total tasks'), findsOneWidget);

      await tester.tap(_overviewTabLabel);
      await tester.pumpAndSettle();
      expect(find.text('Quick actions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('admin dashboard Create task opens the existing task form', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        key: const ValueKey<String>('admin-create-task'),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _adminUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create task').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create task').last);
    await tester.pumpAndSettle();

    expect(find.byType(TaskFormScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'manager dashboard quick actions keep their existing destinations',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('manager-actions'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: _departmentManagerUser()),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _TestTaskRepository(),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Department tasks').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Department tasks').last);
      await tester.pumpAndSettle();
      expect(find.text('Search tasks by title'), findsOneWidget);

      await tester.tap(_overviewTabLabel);
      await tester.pumpAndSettle();
      expect(find.text('Team assignments'), findsOneWidget);

      await tester.ensureVisible(find.text('View reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View reports'));
      await tester.pumpAndSettle();
      expect(find.text('Total tasks'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'employee dashboard previews and quick actions keep their destinations',
    (tester) async {
      final assigned = _dashboardTask(
        id: 51,
        title: 'Draft sprint report',
        priority: TaskPriority.medium,
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      final upcoming = _dashboardTask(
        id: 52,
        title: 'Prepare quarterly review',
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
      );
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('employee-actions'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: _employeeUser()),
          ),
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _PreviewTaskRepository(
            tasks: [assigned],
            upcomingTasks: [upcoming],
          ),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('View all tasks').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View all tasks').first);
      await tester.pumpAndSettle();
      expect(find.text('Search tasks by title'), findsOneWidget);

      await tester.tap(_overviewTabLabel);
      await tester.pumpAndSettle();
      expect(find.text('Upcoming tasks'), findsOneWidget);

      await tester.ensureVisible(find.text('Open my tasks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open my tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Search tasks by title'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dashboard pull to refresh still refreshes the overview', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        key: const ValueKey<String>('dashboard-refresh'),
        authController: AuthController(
          _TestAuthRepository(restoredUser: _adminUser()),
        ),
        adminDashboardRepository: _TestDashboardRepository(0),
        departmentRepository: _TestDepartmentRepository(),
        notificationsRepository: _TestNotificationsRepository(),
        reportsRepository: _TestReportsRepository(),
        taskManagementRepository: _TestTaskRepository(),
        userManagementRepository: _TestUserRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Total tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'all three dashboards fit 360dp without overflow and keep the bottom nav',
    (tester) async {
      tester.view.physicalSize = const ui.Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final destinations = {
        AppRole.admin: 7,
        AppRole.departmentManager: 7,
        AppRole.employee: 5,
      };

      for (final user in [
        _adminUser(),
        _departmentManagerUser(),
        _employeeUser(),
      ]) {
        await tester.pumpWidget(
          MyApp(
            key: ValueKey<String>('360-${user.role.apiName}'),
            authController: AuthController(
              _TestAuthRepository(restoredUser: user),
            ),
            adminDashboardRepository: _TestDashboardRepository(0),
            departmentRepository: _TestDepartmentRepository(),
            notificationsRepository: _TestNotificationsRepository(),
            reportsRepository: _TestReportsRepository(),
            taskManagementRepository: _TestTaskRepository(),
            userManagementRepository: _TestUserRepository(),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: user.role.label);
        expect(
          find.byType(NavigationBar),
          findsOneWidget,
          reason: user.role.label,
        );
        expect(
          find.byType(AppNavigationDestination),
          findsNWidgets(destinations[user.role]!),
          reason: user.role.label,
        );

        // Every section stays reachable by scrolling, without overflow.
        await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: user.role.label);
        expect(
          find.byType(NavigationBar),
          findsOneWidget,
          reason: user.role.label,
        );

        await tester.drag(find.byType(ListView).first, const Offset(0, 4000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: user.role.label);
      }
    },
  );

  testWidgets(
    'RTL dashboards for every role render without overflow at 360dp',
    (tester) async {
      tester.view.physicalSize = const ui.Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final user in [
        _adminUser(),
        _departmentManagerUser(),
        _employeeUser(),
      ]) {
        final localeController = LocaleController(
          preferenceStore: MemoryLocalePreferenceStore(),
          deviceLocale: const Locale('ar'),
        );
        await tester.pumpWidget(
          MyApp(
            key: ValueKey<String>('ar360-${user.role.apiName}'),
            authController: AuthController(
              _TestAuthRepository(restoredUser: user),
            ),
            localeController: localeController,
            adminDashboardRepository: _TestDashboardRepository(0),
            departmentRepository: _TestDepartmentRepository(),
            notificationsRepository: _TestNotificationsRepository(),
            reportsRepository: _TestReportsRepository(),
            taskManagementRepository: _TestTaskRepository(),
            userManagementRepository: _TestUserRepository(),
          ),
        );
        await tester.pumpAndSettle();

        final overview = find.text('نظرة عامة').first;
        expect(overview, findsOneWidget, reason: user.role.label);
        expect(
          Directionality.of(tester.element(overview)),
          TextDirection.rtl,
          reason: user.role.label,
        );
        expect(tester.takeException(), isNull, reason: user.role.label);

        await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: user.role.label);
        expect(
          find.byType(NavigationBar),
          findsOneWidget,
          reason: user.role.label,
        );
      }
    },
  );

  testWidgets(
    'long Arabic labels and mixed Arabic English content fit at 360dp',
    (tester) async {
      tester.view.physicalSize = const ui.Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final user = const AuthUser(
        id: 7,
        name: 'أحمد بن محمد عبدالرحمن الأنصاري',
        email: 'ahmad@example.com',
        role: AppRole.employee,
        department: DepartmentProfile(
          id: 4,
          name: 'قسم الهندسة والتقنية والمعلوماتية',
        ),
      );
      final assigned = _dashboardTask(
        id: 61,
        title: 'مراجعة Release Notes v2.1 وإعداد التقرير النهائي',
        priority: TaskPriority.urgent,
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      final upcoming = _dashboardTask(
        id: 62,
        title: 'تحديث وثائق Documentation لمراجعة الأداء الأسبوعية',
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
      );
      final localeController = LocaleController(
        preferenceStore: MemoryLocalePreferenceStore(),
        deviceLocale: const Locale('ar'),
      );

      await tester.pumpWidget(
        MyApp(
          key: const ValueKey<String>('long-arabic'),
          authController: AuthController(
            _TestAuthRepository(restoredUser: user),
          ),
          localeController: localeController,
          adminDashboardRepository: _TestDashboardRepository(0),
          departmentRepository: _TestDepartmentRepository(),
          notificationsRepository: _TestNotificationsRepository(),
          reportsRepository: _TestReportsRepository(),
          taskManagementRepository: _PreviewTaskRepository(
            tasks: [assigned],
            upcomingTasks: [upcoming],
          ),
          userManagementRepository: _TestUserRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('أحمد بن محمد'), findsOneWidget);
      expect(find.textContaining('قسم الهندسة'), findsOneWidget);
      expect(
        find.text('مراجعة Release Notes v2.1 وإعداد التقرير النهائي'),
        findsOneWidget,
      );
      expect(
        find.text('تحديث وثائق Documentation لمراجعة الأداء الأسبوعية'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'statistics grid wraps into two columns on phones and three on wide screens',
    (tester) async {
      tester.view.physicalSize = const ui.Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const items = [
        DashboardStatItem(
          label: 'Metric one',
          value: 1,
          icon: Icons.looks_one,
          color: Colors.blue,
        ),
        DashboardStatItem(
          label: 'Metric two',
          value: 2,
          icon: Icons.looks_two,
          color: Colors.green,
        ),
        DashboardStatItem(
          label: 'Metric three',
          value: 3,
          icon: Icons.looks_3,
          color: Colors.orange,
        ),
        DashboardStatItem(
          label: 'Metric four',
          value: 4,
          icon: Icons.looks_4,
          color: Colors.red,
        ),
        DashboardStatItem(
          label: 'Metric five',
          value: 5,
          icon: Icons.looks_5,
          color: Colors.purple,
        ),
      ];
      Widget grid() => const MaterialApp(
        home: Scaffold(body: DashboardStatsGrid(items: items)),
      );

      await tester.pumpWidget(grid());
      await tester.pumpAndSettle();

      final one = tester.getRect(find.text('Metric one'));
      final two = tester.getRect(find.text('Metric two'));
      final three = tester.getRect(find.text('Metric three'));
      final five = tester.getRect(find.text('Metric five'));
      expect(one.top, two.top, reason: 'first row holds two columns');
      expect(one.width, two.width, reason: 'columns share equal width');
      expect(three.top, greaterThan(one.top), reason: 'third item wraps');
      expect(five.top, greaterThan(three.top), reason: 'fifth item wraps');
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const ui.Size(700, 800);
      await tester.pumpWidget(grid());
      await tester.pumpAndSettle();

      final wideOne = tester.getRect(find.text('Metric one'));
      final wideThree = tester.getRect(find.text('Metric three'));
      final wideFour = tester.getRect(find.text('Metric four'));
      expect(wideThree.top, wideOne.top, reason: 'wide rows hold three');
      expect(wideFour.top, greaterThan(wideOne.top), reason: 'fourth wraps');
      expect(tester.takeException(), isNull);
    },
  );
}

/// The Overview entry of the shell navigation (rail on wide layouts, bottom
/// bar on phones). Targets the tab itself so it never matches a screen's own
/// "Overview" section header.
final Finder _overviewTabLabel = find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is NavigationBar || widget is NavigationRail,
  ),
  matching: find.text('Overview'),
);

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

  @override
  Future<void> deleteDepartment({required int id}) => throw UnimplementedError();
}

ManagedTask _dashboardTask({
  required int id,
  required String title,
  required TaskPriority priority,
  required DateTime dueDate,
}) => ManagedTask(
  id: id,
  title: title,
  description: 'Task description',
  status: TaskStatus.pending,
  priority: priority,
  dueDate: dueDate,
  createdBy: 1,
  departmentId: 4,
  department: const TaskDepartment(id: 4, name: 'Operations'),
  assignments: const [
    TaskAssignment(
      id: 1,
      userId: 3,
      isResponsible: true,
      user: TaskPerson(id: 3, name: 'Elias Employee'),
    ),
  ],
);

class _PreviewTaskRepository extends _TestTaskRepository {
  _PreviewTaskRepository({this.tasks = const [], this.upcomingTasks = const []});
  final List<ManagedTask> tasks;
  final List<ManagedTask> upcomingTasks;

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
    tasks: tasks,
    currentPage: page,
    lastPage: 1,
    perPage: perPage,
    total: tasks.length,
  );

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => upcomingTasks;

  @override
  Future<ManagedTask> getTask(int id) async {
    final task = tasks.firstWhere(
      (t) => t.id == id,
      orElse: () => upcomingTasks.firstWhere(
        (t) => t.id == id,
        orElse: () => throw StateError('Task $id not found'),
      ),
    );
    return task;
  }

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => [];

  @override
  Future<List<TaskComment>> getComments(int taskId) async => [];

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async => [];
}

class _TestTaskRepository implements TaskManagementRepository {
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
    currentPage: page,
    lastPage: 1,
    perPage: perPage,
    total: 0,
  );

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

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => [];

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => [];

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) async => [];

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) =>
      throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) =>
      throw UnimplementedError();

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) =>
      throw UnimplementedError();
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
    department: DepartmentProfile(id: 4, name: 'Operations'),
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

  @override
  Future<void> sendResetLink({required String email}) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {}
}

class _TestDashboardRepository implements AdminDashboardRepository {
  _TestDashboardRepository(this.departmentCount);

  final int departmentCount;

  @override
  Future<int> fetchDepartmentCount() async => departmentCount;

  @override
  Future<List<DashboardActivity>> fetchRecentActivities() async => const [];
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
  Future<ReportsReport> getReport(ReportsFilters filters) async =>
      ReportsReport.fromResponse(report_data.reportsResponse());
}

class _RetryReportsRepository implements ReportsRepository {
  int _calls = 0;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    _calls++;
    if (_calls == 1) {
      throw const ApiException(
        'Reports temporarily unavailable.',
        statusCode: 500,
      );
    }
    return ReportsReport.fromResponse(report_data.reportsResponse());
  }
}

class _EmptyDepartmentsReportsRepository implements ReportsRepository {
  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async =>
      ReportsReport.fromResponse(
        report_data.reportsResponse(includeDepartmentStatistics: false),
      );
}

class _FailingReportsRepository implements ReportsRepository {
  const _FailingReportsRepository(this.error);
  final ApiException error;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) =>
      Future.error(error);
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
