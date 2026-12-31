import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/departments/data/department_repository.dart';
import 'package:task_system_management_frontend/features/departments/models/department.dart';
import 'package:task_system_management_frontend/features/departments/screens/department_details_screen.dart';
import 'package:task_system_management_frontend/features/departments/screens/department_form_screen.dart';
import 'package:task_system_management_frontend/features/departments/screens/department_list_screen.dart';

void main() {
  testWidgets('department list loads and searches names', (tester) async {
    final repository = _DepartmentRepository(departments: _departments);
    await tester.pumpWidget(_listApp(_admin, repository));
    await tester.pumpAndSettle();

    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Builds products.'), findsOneWidget);

    // Real employee/task totals from the API are rendered per department:
    // Engineering has data, the empty department reports zeros.
    expect(find.text('Employees: 2  ·  Tasks: 5'), findsOneWidget);
    expect(find.text('Employees: 0  ·  Tasks: 0'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'FIN');
    await tester.pumpAndSettle();
    expect(find.text('Engineering'), findsNothing);
    expect(find.text('Finance'), findsOneWidget);
  });

  testWidgets('empty departments show the empty state', (tester) async {
    await tester.pumpWidget(_listApp(_admin, _DepartmentRepository()));
    await tester.pumpAndSettle();
    expect(find.text('No departments yet.'), findsOneWidget);
  });

  testWidgets('department list retries after API failure', (tester) async {
    final repository = _DepartmentRepository(
      departments: _departments,
      failures: 1,
    );
    await tester.pumpWidget(_listApp(_admin, repository));
    await tester.pumpAndSettle();

    expect(find.text('Department service unavailable.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Engineering'), findsOneWidget);
  });

  testWidgets('department details loads API data and opens edit form', (
    tester,
  ) async {
    final repository = _DepartmentRepository(departments: _departments);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: DepartmentDetailsScreen(
          departmentId: 7,
          user: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.detailCalls, 1);
    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('Builds products.'), findsOneWidget);
    expect(find.text('Department ID'), findsOneWidget);
    expect(find.text('Assigned users'), findsNothing);

    await tester.tap(find.byTooltip('Edit department'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      'Engineering',
    );
  });

  testWidgets('department details pull-to-refresh reloads through the existing loader', (
    tester,
  ) async {
    final repository = _DepartmentRepository(departments: _departments);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: DepartmentDetailsScreen(
          departmentId: 7,
          user: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.detailCalls, 1);
    expect(find.text('Engineering'), findsOneWidget);

    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    // Exactly one reload through the existing loader; content stays visible.
    expect(repository.detailCalls, 2);
    expect(find.text('Engineering'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('department form requires a name and handles backend errors', (
    tester,
  ) async {
    final repository = _DepartmentRepository(
      createError: const ApiException(
        'The name has already been taken.',
        statusCode: 422,
        fieldErrors: {
          'name': ['The name has already been taken.'],
        },
      ),
    );
    await tester.pumpWidget(_formApp(_admin, repository));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create department'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a department name.'), findsOneWidget);
    expect(repository.createCalls, 0);

    await tester.enterText(find.byType(TextFormField).first, 'Engineering');
    await tester.tap(find.widgetWithText(FilledButton, 'Create department'));
    await tester.pumpAndSettle();
    expect(find.text('The name has already been taken.'), findsOneWidget);
    expect(repository.createCalls, 1);
  });

  testWidgets('editing prepopulates values and submits changed values', (
    tester,
  ) async {
    final repository = _DepartmentRepository(departments: _departments);
    await tester.pumpWidget(
      _formApp(_admin, repository, department: _departments.first),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      'Engineering',
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      'Builds products.',
    );
    await tester.enterText(fields.at(0), 'Product Engineering');
    await tester.enterText(fields.at(1), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    expect(repository.updatedId, 7);
    expect(repository.updatedName, 'Product Engineering');
    expect(repository.updatedDescription, isNull);
  });

  testWidgets('department management screens deny managers and employees', (
    tester,
  ) async {
    for (final user in [_manager, _employee]) {
      final repository = _DepartmentRepository(departments: _departments);
      await tester.pumpWidget(_listApp(user, repository));
      await tester.pumpAndSettle();
      expect(
        find.text('You do not have permission to manage departments.'),
        findsOneWidget,
      );
      expect(repository.listCalls, 0);

      await tester.pumpWidget(
        localizedMaterialApp(
          home: DepartmentDetailsScreen(
            departmentId: 7,
            user: user,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('You do not have permission to view this department.'),
        findsOneWidget,
      );
      expect(repository.detailCalls, 0);

      await tester.pumpWidget(_formApp(user, repository));
      await tester.pumpAndSettle();
      expect(
        find.text('You do not have permission to manage departments.'),
        findsOneWidget,
      );
      expect(repository.createCalls, 0);
    }
  });

  testWidgets('admin deletes department and sees success', (tester) async {
    final repository = _DepartmentRepository(departments: List.of(_departments));
    await tester.pumpWidget(_listApp(_admin, repository));
    await tester.pumpAndSettle();

    expect(find.text('Engineering'), findsOneWidget);
    expect(repository.deleteCalls, 0);

    await tester.tap(find.byTooltip('Delete department').first);
    await tester.pumpAndSettle();

    // Confirmation dialog appears
    expect(find.text('Delete department'), findsOneWidget);
    expect(
      find.text('Are you sure you want to delete this department? "Engineering"?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(repository.deleteCalls, 1);
    expect(repository.deletedId, 7);
  });

  testWidgets('admin delete shows backend error for department with tasks', (
    tester,
  ) async {
    final repository = _DepartmentRepository(
      departments: List.of(_departments),
      deleteError: const ApiException(
        'This department cannot be deleted because it contains associated records.',
        statusCode: 409,
        fieldErrors: {
          'errors': [
            'Cannot delete: 1 task(s) are assigned to this department.',
          ],
        },
      ),
    );
    await tester.pumpWidget(_listApp(_admin, repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete department').first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(repository.deleteCalls, 1);
    expect(
      find.text(
        'Cannot delete: 1 task(s) are assigned to this department.',
      ),
      findsOneWidget,
    );
    // Department still shown (not deleted)
    expect(find.text('Engineering'), findsOneWidget);
  });

  testWidgets('admin cancels delete confirmation', (tester) async {
    final repository = _DepartmentRepository(departments: List.of(_departments));
    await tester.pumpWidget(_listApp(_admin, repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete department').first);
    await tester.pumpAndSettle();

    expect(find.text('Delete department'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(repository.deleteCalls, 0);
    expect(find.text('Engineering'), findsOneWidget);
  });
}

Widget _listApp(AuthUser user, DepartmentRepository repository) {
  return localizedMaterialApp(
    home: DepartmentListScreen(
      user: user,
      repository: repository,
      onLogout: () async {},
    ),
  );
}

Widget _formApp(
  AuthUser user,
  DepartmentRepository repository, {
  Department? department,
}) {
  return localizedMaterialApp(
    home: DepartmentFormScreen(
      user: user,
      repository: repository,
      onLogout: () async {},
      department: department,
    ),
  );
}

const _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

const _manager = AuthUser(
  id: 2,
  name: 'Manager',
  email: 'manager@example.test',
  role: AppRole.departmentManager,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

const _employee = AuthUser(
  id: 3,
  name: 'Employee',
  email: 'employee@example.test',
  role: AppRole.employee,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

final _departments = [
  Department(
    id: 7,
    name: 'Engineering',
    description: 'Builds products.',
    employeesCount: 2,
    tasksCount: 5,
    createdAt: null,
    updatedAt: null,
  ),
  Department(id: 8, name: 'Finance', description: 'Manages budgets.'),
];

class _DepartmentRepository implements DepartmentRepository {
  _DepartmentRepository({
    this.departments = const [],
    this.failures = 0,
    this.createError,
    this.deleteError,
  });

  final List<Department> departments;
  final int failures;
  final ApiException? createError;
  final ApiException? deleteError;
  int listCalls = 0;
  int detailCalls = 0;
  int createCalls = 0;
  int deleteCalls = 0;
  int? deletedId;
  int? updatedId;
  String? updatedName;
  String? updatedDescription;

  @override
  Future<List<Department>> getDepartments() async {
    listCalls++;
    if (listCalls <= failures) {
      throw const ApiException(
        'Department service unavailable.',
        statusCode: 500,
      );
    }
    return departments;
  }

  @override
  Future<Department> getDepartment(int id) async {
    detailCalls++;
    return departments.singleWhere((department) => department.id == id);
  }

  @override
  Future<Department> createDepartment({
    required String name,
    required String? description,
  }) async {
    createCalls++;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return Department(id: 9, name: name, description: description);
  }

  @override
  Future<Department> updateDepartment({
    required int id,
    required String name,
    required String? description,
  }) async {
    updatedId = id;
    updatedName = name;
    updatedDescription = description;
    return Department(id: id, name: name, description: description);
  }

  @override
  Future<void> deleteDepartment({required int id}) async {
    deleteCalls++;
    deletedId = id;
    if (deleteError != null) {
      throw deleteError!;
    }
    departments.removeWhere((department) => department.id == id);
  }
}
