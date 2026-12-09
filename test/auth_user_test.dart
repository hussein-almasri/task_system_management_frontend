import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/models/login_response.dart';

void main() {
  test('parses backend role and nullable department from /api/me', () {
    final user = AuthUser.fromJson({
      'id': 42,
      'name': 'Alex Manager',
      'email': 'alex@example.com',
      'role': {'id': 2, 'name': 'department_manager'},
      'department': {'id': 7, 'name': 'Operations'},
    });

    expect(user.role, AppRole.departmentManager);
    expect(user.department?.id, 7);
    expect(user.department?.name, 'Operations');
  });

  test('accepts a null department and rejects unsupported backend roles', () {
    final profile = {
      'id': 1,
      'name': 'Admin',
      'email': 'admin@example.com',
      'role': {'id': 1, 'name': 'admin'},
      'department': null,
    };

    expect(AuthUser.fromJson(profile).department, isNull);
    expect(
      () => AuthUser.fromJson({
        ...profile,
        'role': {'id': 4, 'name': 'guest'},
      }),
      throwsFormatException,
    );
  });

  test('parses the actual Laravel login response shape', () {
    final response = LoginResponse.fromJson({
      'message': 'Login successful.',
      'token': 'opaque-token-value',
      'user': {
        'id': 42,
        'name': 'Alex Manager',
        'email': 'alex@example.com',
        'role': 'department_manager',
        'department_id': 7,
      },
    });

    expect(response.token, 'opaque-token-value');
    expect(response.user.role, AppRole.departmentManager);
    expect(response.user.departmentId, 7);
  });
}
