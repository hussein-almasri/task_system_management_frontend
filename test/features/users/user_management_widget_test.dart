import 'package:task_system_management_frontend/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';
import 'package:task_system_management_frontend/features/users/screens/user_form_screen.dart';
import 'package:task_system_management_frontend/features/users/screens/user_list_screen.dart';

void main() {
  testWidgets('user list searches locally and opens details', (tester) async {
    final repository = _WidgetUserRepository(users: [_employee, _manager]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jordan Employee'), findsOneWidget);
    expect(find.text('Taylor Manager'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'taylor@');
    await tester.pumpAndSettle();
    expect(find.text('Jordan Employee'), findsNothing);
    expect(find.text('Taylor Manager'), findsOneWidget);

    await tester.tap(find.text('Taylor Manager'));
    await tester.pumpAndSettle();
    expect(find.text('User details'), findsOneWidget);
    expect(find.text('Taylor Manager'), findsOneWidget);
  });

  testWidgets('empty user list has a useful empty state', (tester) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: _WidgetUserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No users yet'), findsOneWidget);
    expect(find.text('Create a user to get started.'), findsOneWidget);
  });

  testWidgets('list shows loading and retries an API parsing error', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(userLoadFailures: 1);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Users response could not be read.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No users yet'), findsOneWidget);
  });

  testWidgets('list recovers from parser errors that are Dart Errors', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(
      userLoadFailures: 1,
      userLoadError: StateError('invalid decoded response'),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Users could not be loaded. Please try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No users yet'), findsOneWidget);
  });

  testWidgets('a failed roles request is reported separately from users', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(
      users: [_employee],
      roleLoadFailures: 1,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jordan Employee'), findsOneWidget);
    expect(
      find.text('Role options response could not be read.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.person_add_alt_1),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Role options response could not be read.'), findsNothing);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.person_add_alt_1),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('form validates role and department requirements', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserFormScreen(
          admin: _admin,
          repository: _WidgetUserRepository(),
          onLogout: () async {},
          roles: _roles,
          departments: _departments,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create user'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create user'));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().userNameRequired), findsOneWidget);
    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(find.text('Enter a password.'), findsOneWidget);
    expect(find.text('Select a role.'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create user'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create user'));
    await tester.pumpAndSettle();
    expect(find.text('Select a department.'), findsOneWidget);
  });

  testWidgets('editing leaves password unchanged when the field is blank', (
    tester,
  ) async {
    final repository = _WidgetUserRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserFormScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
          roles: _roles,
          departments: _departments,
          user: _employee,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Save changes'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    expect(repository.updateCalled, isTrue);
    expect(repository.lastPassword, isNull);
  });

  testWidgets('legacy blank user opens and can be corrected in edit form', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(users: [_legacyUser]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unnamed user'), findsOneWidget);
    expect(find.text('No email provided'), findsOneWidget);
    await tester.tap(find.text('Unnamed user'));
    await tester.pumpAndSettle();
    expect(find.text('Unnamed user'), findsOneWidget);
    expect(find.text('No email provided'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit user'));
    await tester.pumpAndSettle();
    final nameField = find.byType(TextFormField).at(0);
    final emailField = find.byType(TextFormField).at(1);
    expect(tester.widget<TextFormField>(nameField).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(emailField).controller!.text, isEmpty);

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Save changes'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().userNameRequired), findsOneWidget);
    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(repository.updateCalled, isFalse);

    await tester.enterText(nameField, 'Legacy User Corrected');
    await tester.enterText(emailField, 'legacy.corrected@example.com');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Save changes'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    expect(repository.lastUpdatedName, 'Legacy User Corrected');
    expect(repository.lastUpdatedEmail, 'legacy.corrected@example.com');
  });

  testWidgets('non-admin users cannot enter the module', (tester) async {
    var requests = 0;
    final repository = _WidgetUserRepository(onRequest: () => requests++);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _employeeAuthUser,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('You do not have permission to manage users.'),
      findsOneWidget,
    );
    expect(requests, 0);
  });

  testWidgets('deactivation requires confirmation and updates the status', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(users: [_employee]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate user'));
    await tester.pumpAndSettle();

    expect(
      find.text('Jordan Employee will no longer be able to access the system.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();

    expect(repository.lastStatus, UserStatus.inactive);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('User deactivated successfully.'), findsOneWidget);
  });

  testWidgets('activation updates an inactive account', (tester) async {
    final repository = _WidgetUserRepository(users: [_manager]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taylor Manager'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activate user'));
    await tester.pumpAndSettle();

    expect(repository.lastStatus, UserStatus.active);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('User activated successfully.'), findsOneWidget);
  });

  testWidgets('administrator cannot deactivate their own account', (
    tester,
  ) async {
    final repository = _WidgetUserRepository(users: [_adminManagedUser]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: UserListScreen(
          admin: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amina Admin'));
    await tester.pumpAndSettle();

    final action = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Your account cannot be deactivated'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(action.onPressed, isNull);
    expect(repository.lastStatus, isNull);
  });
}

const _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'amina@example.com',
  role: AppRole.admin,
  department: null,
);

const _employeeAuthUser = AuthUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'jordan@example.com',
  role: AppRole.employee,
  department: null,
);

const _roles = [
  UserRoleOption(id: 1, name: 'admin'),
  UserRoleOption(id: 2, name: 'department_manager'),
  UserRoleOption(id: 3, name: 'employee'),
];

const _departments = [UserDepartmentOption(id: 7, name: 'Operations')];

const _employee = ManagedUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'jordan@example.com',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 7,
  departmentName: 'Operations',
);

const _manager = ManagedUser(
  id: 14,
  name: 'Taylor Manager',
  email: 'taylor@example.com',
  status: UserStatus.inactive,
  roleId: 2,
  roleName: 'department_manager',
  departmentId: 7,
  departmentName: 'Operations',
);

const _legacyUser = ManagedUser(
  id: 10,
  name: '  ',
  email: '\t',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 7,
  departmentName: 'Operations',
);

const _adminManagedUser = ManagedUser(
  id: 1,
  name: 'Amina Admin',
  email: 'amina@example.com',
  status: UserStatus.active,
  roleId: 1,
  roleName: 'admin',
  departmentId: null,
  departmentName: null,
);

class _WidgetUserRepository implements UserManagementRepository {
  _WidgetUserRepository({
    this.users = const [],
    this.onRequest,
    this.userLoadFailures = 0,
    this.roleLoadFailures = 0,
    this.userLoadError,
  });

  final List<ManagedUser> users;
  final VoidCallback? onRequest;
  final int userLoadFailures;
  final int roleLoadFailures;
  final Object? userLoadError;
  int _userLoadAttempts = 0;
  int _roleLoadAttempts = 0;
  UserStatus? lastStatus;
  bool updateCalled = false;
  String? lastPassword;
  String? lastUpdatedName;
  String? lastUpdatedEmail;

  void _requested() => onRequest?.call();

  @override
  Future<List<ManagedUser>> getUsers() async {
    _requested();
    if (_userLoadAttempts++ < userLoadFailures) {
      final error = userLoadError;
      if (error != null) {
        throw error;
      }
      throw const FormatException('Malformed users list.');
    }
    return users;
  }

  @override
  Future<ManagedUser> getUser(int id) async {
    _requested();
    return users.singleWhere((user) => user.id == id);
  }

  @override
  Future<List<UserRoleOption>> getRoles() async {
    _requested();
    if (_roleLoadAttempts++ < roleLoadFailures) {
      throw const FormatException('Malformed role list.');
    }
    return _roles;
  }

  @override
  Future<List<UserDepartmentOption>> getDepartments() async {
    _requested();
    return _departments;
  }

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) async {
    return _employee;
  }

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) async {
    updateCalled = true;
    lastPassword = password;
    lastUpdatedName = name;
    lastUpdatedEmail = email;
    return _employee;
  }

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) async {
    _requested();
    lastStatus = status;
    return ManagedUser(
      id: _employee.id,
      name: _employee.name,
      email: _employee.email,
      status: status,
      roleId: _employee.roleId,
      roleName: _employee.roleName,
      departmentId: _employee.departmentId,
      departmentName: _employee.departmentName,
    );
  }
}
