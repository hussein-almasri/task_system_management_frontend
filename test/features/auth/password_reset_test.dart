import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/auth/data/auth_repository.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/screens/forgot_password_screen.dart';
import 'package:task_system_management_frontend/features/auth/screens/login_screen.dart';
import 'package:task_system_management_frontend/features/auth/state/auth_controller.dart';

import '../../helpers/localized_material_app.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.shouldFail = false});

  final bool shouldFail;
  int sendResetLinkCalls = 0;
  int resetPasswordCalls = 0;
  String? lastEmail;
  String? lastToken;
  String? lastPassword;

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<void> sendResetLink({required String email}) async {
    sendResetLinkCalls++;
    lastEmail = email;
    if (shouldFail) {
      throw const AppException('Reset link failed.');
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    resetPasswordCalls++;
    lastEmail = email;
    lastToken = token;
    lastPassword = password;
    if (shouldFail) {
      throw const AppException('Reset failed.');
    }
  }
}

void main() {
  testWidgets('login screen shows forgot password link', (tester) async {
    final controller = AuthController(_FakeAuthRepository());
    await tester.pumpWidget(
      localizedMaterialApp(
        home: LoginScreen(controller: controller),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets('forgot password screen shows validation error for invalid email', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    final controller = AuthController(repository);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: ForgotPasswordScreen(controller: controller),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).first,
      'not-an-email',
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Send reset link').last);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(repository.sendResetLinkCalls, 0);
  });

  testWidgets('forgot password sends reset link and shows success', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    final controller = AuthController(repository);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: ForgotPasswordScreen(controller: controller),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.test',
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Send reset link').last);
    await tester.pumpAndSettle();

    expect(repository.sendResetLinkCalls, 1);
    expect(repository.lastEmail, 'user@example.test');
    expect(
      find.text(
        'If an account exists for this email, a password reset link has been sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('forgot password shows error message on failure', (tester) async {
    final repository = _FakeAuthRepository(shouldFail: true);
    final controller = AuthController(repository);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: ForgotPasswordScreen(controller: controller),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.test',
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Send reset link').last);
    await tester.pumpAndSettle();

    expect(find.text('Reset link failed.'), findsOneWidget);
  });

  testWidgets('AuthController sends reset link through repository', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    final controller = AuthController(repository);

    await controller.sendResetLink(email: 'user@example.test');
    await tester.pump();

    expect(repository.sendResetLinkCalls, 1);
    expect(repository.lastEmail, 'user@example.test');
    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.sent);
  });

  testWidgets('AuthController shows error on reset link failure', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(shouldFail: true);
    final controller = AuthController(repository);

    await controller.sendResetLink(email: 'user@example.test');
    await tester.pump();

    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.error);
    expect(controller.state.resetPasswordErrorMessage, 'Reset link failed.');
  });

  testWidgets('AuthController resets password through repository', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    final controller = AuthController(repository);

    await controller.resetPassword(
      email: 'user@example.test',
      token: 'reset-token-123',
      password: 'newpassword123',
      passwordConfirmation: 'newpassword123',
    );
    await tester.pump();

    expect(repository.resetPasswordCalls, 1);
    expect(repository.lastEmail, 'user@example.test');
    expect(repository.lastToken, 'reset-token-123');
    expect(repository.lastPassword, 'newpassword123');
    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.reset);
  });

  testWidgets('AuthController shows error on password reset failure', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(shouldFail: true);
    final controller = AuthController(repository);

    await controller.resetPassword(
      email: 'user@example.test',
      token: 'reset-token-123',
      password: 'newpassword123',
      passwordConfirmation: 'newpassword123',
    );
    await tester.pump();

    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.error);
    expect(controller.state.resetPasswordErrorMessage, 'Reset failed.');
  });

  testWidgets('AuthController clears reset password state', (tester) async {
    final repository = _FakeAuthRepository();
    final controller = AuthController(repository);

    await controller.sendResetLink(email: 'user@example.test');
    await tester.pump();
    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.sent);

    controller.clearResetPasswordState();
    await tester.pump();
    expect(controller.state.resetPasswordStatus, ResetPasswordStatus.idle);
    expect(controller.state.resetPasswordErrorMessage, isNull);
  });
}
