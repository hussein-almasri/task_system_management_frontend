class Department {
  const Department({
    required this.id,
    required this.name,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.employeesCount = 0,
    this.tasksCount = 0,
  });

  final int id;
  final String name;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int employeesCount;
  final int tasksCount;

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: _readInt(json['id'], 'department.id'),
      name: _readString(json['name'], 'department.name'),
      description: _readOptionalString(
        json['description'],
        'department.description',
      ),
      createdAt: _readDateTime(json['created_at'], 'department.created_at'),
      updatedAt: _readDateTime(json['updated_at'], 'department.updated_at'),
      employeesCount: _readOptionalInt(
        json['employees_count'],
        'department.employees_count',
      ) ?? 0,
      tasksCount: _readOptionalInt(
        json['tasks_count'],
        'department.tasks_count',
      ) ?? 0,
    );
  }
}

int? _readOptionalInt(Object? value, String field) {
  if (value == null) return null;
  return _readInt(value, field);
}

int _readInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('The response contains an invalid $field.');
}

String _readString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
}

String? _readOptionalString(Object? value, String field) {
  return value == null ? null : _readString(value, field);
}

DateTime? _readDateTime(Object? value, String field) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw FormatException('The response contains an invalid $field.');
}

List<Department> filterDepartments(
  Iterable<Department> departments, {
  String query = '',
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return departments
      .where(
        (department) => department.name.toLowerCase().contains(normalizedQuery),
      )
      .toList(growable: false);
}
