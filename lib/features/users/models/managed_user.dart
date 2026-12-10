enum UserStatus {
  active('active', 'Active'),
  inactive('inactive', 'Inactive');

  const UserStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserStatus parse(Object? value) {
    for (final status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    throw const FormatException('The user status is not supported.');
  }
}

class UserRoleOption {
  const UserRoleOption({required this.id, required this.name});

  final int id;
  final String name;
  String get label => _formatLabel(name);

  factory UserRoleOption.fromJson(Map<String, dynamic> json) {
    return UserRoleOption(
      id: _readInt(json['id'], 'role.id'),
      name: _readString(json['name'], 'role.name'),
    );
  }
}

class UserDepartmentOption {
  const UserDepartmentOption({required this.id, required this.name});

  final int id;
  final String name;
  factory UserDepartmentOption.fromJson(Map<String, dynamic> json) {
    return UserDepartmentOption(
      id: _readInt(json['id'], 'department.id'),
      name: _readString(json['name'], 'department.name'),
    );
  }
}

class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.roleId,
    required this.roleName,
    required this.departmentId,
    required this.departmentName,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String email;
  final UserStatus status;
  final int roleId;
  final String roleName;
  final int? departmentId;
  final String? departmentName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get roleLabel => _formatLabel(roleName);
  String get displayName => name.trim().isEmpty ? 'Unnamed user' : name.trim();
  String get displayEmail =>
      email.trim().isEmpty ? 'No email provided' : email.trim();

  factory ManagedUser.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    if (role is! Map) {
      throw const FormatException('The user response did not include a role.');
    }
    final roleData = Map<String, dynamic>.from(role);

    final departmentValue = json['department'];
    Map<String, dynamic>? department;
    if (departmentValue != null) {
      if (departmentValue is! Map) {
        throw const FormatException(
          'The user department has an invalid format.',
        );
      }
      department = Map<String, dynamic>.from(departmentValue);
    }

    return ManagedUser(
      id: _readInt(json['id'], 'user.id'),
      name: _readLegacyUserString(json['name'], 'user.name'),
      email: _readLegacyUserString(json['email'], 'user.email'),
      status: UserStatus.parse(json['status']),
      roleId: _readInt(json['role_id'], 'user.role_id'),
      roleName: _readString(roleData['name'], 'user.role.name'),
      departmentId: json['department_id'] == null
          ? null
          : _readInt(json['department_id'], 'user.department_id'),
      departmentName: department == null
          ? null
          : _readString(department['name'], 'user.department.name'),
      createdAt: _readDateTime(json['created_at']),
      updatedAt: _readDateTime(json['updated_at']),
    );
  }
}

List<ManagedUser> filterManagedUsers(
  Iterable<ManagedUser> users, {
  String query = '',
  int? roleId,
  int? departmentId,
  UserStatus? status,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return users
      .where((user) {
        final matchesQuery =
            normalizedQuery.isEmpty ||
            user.name.toLowerCase().contains(normalizedQuery) ||
            user.email.toLowerCase().contains(normalizedQuery);
        return matchesQuery &&
            (roleId == null || user.roleId == roleId) &&
            (departmentId == null || user.departmentId == departmentId) &&
            (status == null || user.status == status);
      })
      .toList(growable: false);
}

int _readInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  throw FormatException('The response contains an invalid $field.');
}

String _readString(Object? value, String field) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
}

String _readLegacyUserString(Object? value, String field) {
  if (value == null) {
    return '';
  }
  if (value is String) {
    return value.trim();
  }
  throw FormatException('The response contains an invalid $field.');
}

DateTime? _readDateTime(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw const FormatException('The response contains an invalid timestamp.');
}

String _formatLabel(String value) {
  return value
      .split('_')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}
