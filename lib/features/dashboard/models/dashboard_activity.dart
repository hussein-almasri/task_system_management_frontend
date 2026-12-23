class DashboardActivity {
  const DashboardActivity({
    required this.id,
    required this.action,
    this.oldValue,
    this.newValue,
    required this.createdAt,
    this.user,
    this.task,
  });

  final int id;
  final String action;
  final String? oldValue;
  final String? newValue;
  final DateTime? createdAt;
  final DashboardActivityUser? user;
  final DashboardActivityTask? task;

  factory DashboardActivity.fromJson(Map<String, dynamic> json) {
    return DashboardActivity(
      id: _readInt(json['id'], 'activity.id'),
      action: _readString(json['action'], 'activity.action'),
      oldValue: _readOptionalString(json['old_value'], 'activity.old_value'),
      newValue: _readOptionalString(json['new_value'], 'activity.new_value'),
      createdAt: _readDateTime(json['created_at'], 'activity.created_at'),
      user: _readOptionalObject(
        json['user'],
        'activity.user',
        DashboardActivityUser.fromJson,
      ),
      task: _readOptionalObject(
        json['task'],
        'activity.task',
        DashboardActivityTask.fromJson,
      ),
    );
  }
}

class DashboardActivityUser {
  const DashboardActivityUser({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory DashboardActivityUser.fromJson(Map<String, dynamic> json) {
    return DashboardActivityUser(
      id: _readInt(json['id'], 'activity.user.id'),
      name: _readString(json['name'], 'activity.user.name'),
    );
  }
}

class DashboardActivityTask {
  const DashboardActivityTask({
    required this.id,
    required this.title,
  });

  final int id;
  final String title;

  factory DashboardActivityTask.fromJson(Map<String, dynamic> json) {
    return DashboardActivityTask(
      id: _readInt(json['id'], 'activity.task.id'),
      title: _readString(json['title'], 'activity.task.title'),
    );
  }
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
  if (value == null) return null;
  return _readString(value, field);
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

T? _readOptionalObject<T>(
  Object? value,
  String field,
  T Function(Map<String, dynamic>) parse,
) {
  if (value == null) return null;
  if (value is Map) {
    return parse(Map<String, dynamic>.from(value));
  }
  throw FormatException('The response contains an invalid $field.');
}
