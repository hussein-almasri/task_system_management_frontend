enum AppRole {
  admin('admin', 'Administrator'),
  departmentManager('department_manager', 'Department manager'),
  employee('employee', 'Employee');

  const AppRole(this.apiName, this.label);

  final String apiName;
  final String label;

  static AppRole? fromApiName(String? name) {
    for (final role in AppRole.values) {
      if (role.apiName == name) {
        return role;
      }
    }
    return null;
  }
}

class DepartmentProfile {
  const DepartmentProfile({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory DepartmentProfile.fromJson(Map<String, dynamic> json) {
    return DepartmentProfile(
      id: _readInt(json['id'], 'department.id'),
      name: _readString(json['name'], 'department.name'),
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
  });

  final int id;
  final String name;
  final String email;
  final AppRole role;
  final DepartmentProfile? department;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final roleValue = json['role'];
    if (roleValue is! Map) {
      throw const FormatException('The user profile did not include a role object.');
    }
    final roleData = Map<String, dynamic>.from(roleValue);
    final roleName = roleData['name'];
    final role = AppRole.fromApiName(roleName is String ? roleName : null);
    if (role == null) {
      throw const FormatException('The user profile contains an unsupported role.');
    }

    final departmentValue = json['department'];
    DepartmentProfile? department;
    if (departmentValue != null) {
      if (departmentValue is! Map) {
        throw const FormatException('The department profile has an invalid format.');
      }
      department = DepartmentProfile.fromJson(
        Map<String, dynamic>.from(departmentValue),
      );
    }

    return AuthUser(
      id: _readInt(json['id'], 'user.id'),
      name: _readString(json['name'], 'user.name'),
      email: _readString(json['email'], 'user.email'),
      role: role,
      department: department,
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
  throw FormatException('The user profile contains an invalid $field.');
}

String _readString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('The user profile contains an invalid $field.');
}
