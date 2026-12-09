import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/app/my_app.dart';
import 'package:task_system_management_frontend/features/auth/data/auth_repository.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/state/auth_controller.dart';

void main() {
  testWidgets('login screen validates credentials and offers no role selector', (
    tester,
  ) async {
    final controller = AuthController(_TestAuthRepository());
    await tester.pumpWidget(MyApp(authController: controller));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Role'), findsNothing);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
  });
}

class _TestAuthRepository implements AuthRepository {
  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}
