import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/departments/data/department_repository.dart';
import 'package:task_system_management_frontend/features/departments/models/department.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';
import 'package:task_system_management_frontend/features/reports/screens/reports_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

import 'reports_test_data.dart';

void main() {
  testWidgets('renders overview, distributions, and an empty trend', (
    tester,
  ) async {
    await _pumpReportsScreen(
      tester,
      user: _employee(),
      response: reportsResponse(
        includeDepartmentStatistics: false,
        completionTrend: [],
      ),
    );

    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Status distribution'), findsOneWidget);
    expect(find.text('Priority distribution'), findsOneWidget);
    expect(
      find.text('No recorded completion transitions for this period.'),
      findsOneWidget,
    );
    expect(find.text('Department statistics'), findsNothing);
    expect(find.text('Morgan Employee'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders department and employee breakdown metrics', (
    tester,
  ) async {
    await _pumpReportsScreen(tester, user: _admin());

    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Completion rate: 36.36%'), findsOneWidget);
    expect(find.text('Assigned tasks: 5'), findsOneWidget);
    expect(find.text('Responsible tasks: 2'), findsOneWidget);
    expect(find.text('Overdue assigned tasks: 1'), findsOneWidget);
  });

  testWidgets('shows selectors only for roles allowed to use them', (
    tester,
  ) async {
    await _pumpReportsScreen(tester, user: _admin());
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reports-employee-filter')),
      findsOneWidget,
    );

    await _pumpReportsScreen(tester, user: _manager());
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reports-employee-filter')),
      findsOneWidget,
    );
    expect(find.text('Engineering'), findsOneWidget);

    await _pumpReportsScreen(
      tester,
      user: _employee(),
      response: reportsResponse(includeDepartmentStatistics: false),
    );
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('reports-employee-filter')), findsNothing);
    expect(find.text('Department'), findsNothing);
    expect(find.text('Employee'), findsNothing);
  });

  testWidgets(
    'admin employee options follow department and apply deliberately',
    (tester) async {
      final repository = await _pumpReportsScreen(tester, user: _admin());

      await tester.tap(find.byKey(const ValueKey('reports-department-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engineering').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reports-employee-filter')));
      await tester.pumpAndSettle();

      expect(find.text('Other Department Employee'), findsNothing);
      await tester.tap(find.text('Morgan Employee').last);
      await tester.pumpAndSettle();
      expect(repository.calls, 1);

      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();

      expect(repository.calls, 2);
      expect(repository.lastFilters!.departmentId, 4);
      expect(repository.lastFilters!.employeeId, 9);
    },
  );
}

Future<_FakeReportsRepository> _pumpReportsScreen(
  WidgetTester tester, {
  required AuthUser user,
  Map<String, dynamic>? response,
}) async {
  final repository = _FakeReportsRepository(response ?? reportsResponse());
  await tester.pumpWidget(
    localizedMaterialApp(
      theme: AppTheme.light,
      home: ReportsScreen(
        user: user,
        repository: repository,
        departmentRepository: _FakeDepartmentRepository(),
        userManagementRepository: _FakeUserRepository(),
        onLogout: () async {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

AuthUser _admin() => const AuthUser(
  id: 1,
  name: 'Admin',
  email: 'admin@example.com',
  role: AppRole.admin,
  department: null,
);

AuthUser _manager() => const AuthUser(
  id: 2,
  name: 'Manager',
  email: 'manager@example.com',
  role: AppRole.departmentManager,
  department: DepartmentProfile(id: 4, name: 'Engineering'),
);

AuthUser _employee() => const AuthUser(
  id: 3,
  name: 'Employee',
  email: 'employee@example.com',
  role: AppRole.employee,
  department: DepartmentProfile(id: 4, name: 'Engineering'),
);

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository(Map<String, dynamic> response)
    : _report = ReportsReport.fromResponse(response);

  final ReportsReport _report;
  int calls = 0;
  ReportsFilters? lastFilters;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    calls++;
    lastFilters = filters;
    return _report;
  }
}

class _FakeDepartmentRepository implements DepartmentRepository {
  @override
  Future<List<Department>> getDepartments() async => const [
    Department(id: 4, name: 'Engineering'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> getUsers() async => const [
    ManagedUser(
      id: 9,
      name: 'Morgan Employee',
      email: 'morgan@example.com',
      status: UserStatus.active,
      roleId: 3,
      roleName: 'employee',
      departmentId: 4,
      departmentName: 'Engineering',
    ),
    ManagedUser(
      id: 10,
      name: 'Other Department Employee',
      email: 'other@example.com',
      status: UserStatus.active,
      roleId: 3,
      roleName: 'employee',
      departmentId: 5,
      departmentName: 'Operations',
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
