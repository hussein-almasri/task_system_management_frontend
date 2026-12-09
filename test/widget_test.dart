import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/app/my_app.dart';
import 'package:task_system_management_frontend/features/auth/data/auth_repository.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/state/auth_controller.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';

void main() {
  testWidgets(
    'login screen validates credentials and offers no role selector',
    (tester) async {
      final controller = AuthController(_TestAuthRepository());
      await tester.pumpWidget(
        MyApp(
          authController: controller,
          adminDashboardRepository: _TestDashboardRepository(0),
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
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Amina Admin'), findsOneWidget);
    expect(find.text('Total departments'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('User Management'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(3));
    expect(
      find.text('Some dashboard statistics are not available yet.'),
      findsOneWidget,
    );
    expect(find.text('Not available yet'), findsNWidgets(2));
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });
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
