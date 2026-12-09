import 'auth_user.dart';

class LoginResponse {
  const LoginResponse({
    required this.message,
    required this.token,
    required this.user,
  });

  final String message;
  final String token;
  final LoginUser user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final userValue = json['user'];
    if (userValue is! Map) {
      throw const FormatException('The login response did not include a user object.');
    }

    return LoginResponse(
      message: _readString(json['message'], 'message'),
      token: _readString(json['token'], 'token'),
      user: LoginUser.fromJson(Map<String, dynamic>.from(userValue)),
    );
  }
}

class LoginUser {
  const LoginUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.departmentId,
  });

  final int id;
  final String name;
  final String email;
  final AppRole role;
  final int? departmentId;

  factory LoginUser.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'];
    final role = AppRole.fromApiName(roleName is String ? roleName : null);
    if (role == null) {
      throw const FormatException('The login response contains an unsupported role.');
    }

    final departmentIdValue = json['department_id'];
    return LoginUser(
      id: _readInt(json['id'], 'user.id'),
      name: _readString(json['name'], 'user.name'),
      email: _readString(json['email'], 'user.email'),
      role: role,
      departmentId: departmentIdValue == null
          ? null
          : _readInt(departmentIdValue, 'user.department_id'),
    );
  }
}

int _readInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  throw FormatException('The login response contains an invalid $field.');
}

String _readString(Object? value, String field) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  throw FormatException('The login response contains an invalid $field.');
}
