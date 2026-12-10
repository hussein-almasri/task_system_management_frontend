import '../../auth/models/auth_user.dart';

enum TaskStatus {
  pending('pending', 'Pending'),
  inProgress('in_progress', 'In progress'),
  onHold('on_hold', 'On hold'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  const TaskStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static TaskStatus parse(Object? value) {
    for (final status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    throw const FormatException('The task status is not supported.');
  }
}

enum TaskPriority {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High'),
  urgent('urgent', 'Urgent');

  const TaskPriority(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static TaskPriority parse(Object? value) {
    for (final priority in values) {
      if (priority.apiValue == value) {
        return priority;
      }
    }
    throw const FormatException('The task priority is not supported.');
  }
}

class TaskPerson {
  const TaskPerson({required this.id, required this.name, this.email});

  final int id;
  final String name;
  final String? email;

  factory TaskPerson.fromJson(Map<String, dynamic> json) {
    return TaskPerson(
      id: _readInt(json['id'], 'person.id'),
      name: _readString(json['name'], 'person.name'),
      email: _readOptionalString(json['email'], 'person.email'),
    );
  }
}

class TaskDepartment {
  const TaskDepartment({required this.id, required this.name});

  final int id;
  final String name;

  factory TaskDepartment.fromJson(Map<String, dynamic> json) {
    return TaskDepartment(
      id: _readInt(json['id'], 'department.id'),
      name: _readString(json['name'], 'department.name'),
    );
  }
}

class TaskAssignment {
  const TaskAssignment({
    required this.id,
    required this.userId,
    required this.isResponsible,
    this.user,
    this.assignedAt,
  });

  final int id;
  final int userId;
  final bool isResponsible;
  final TaskPerson? user;
  final DateTime? assignedAt;

  factory TaskAssignment.fromJson(Map<String, dynamic> json) {
    return TaskAssignment(
      id: _readInt(json['id'], 'assignment.id'),
      userId: _readInt(json['user_id'], 'assignment.user_id'),
      isResponsible: _readBool(
        json['is_responsible'],
        'assignment.is_responsible',
      ),
      user: _readOptionalObject(
        json['user'],
        'assignment.user',
        TaskPerson.fromJson,
      ),
      assignedAt: _readDateTime(json['assigned_at'], 'assignment.assigned_at'),
    );
  }
}

class TaskHistoryEntry {
  const TaskHistoryEntry({
    required this.id,
    required this.taskId,
    required this.action,
    required this.createdAt,
    this.userId,
    this.oldValue,
    this.newValue,
    this.user,
  });

  final int id;
  final int taskId;
  final int? userId;
  final String action;
  final String? oldValue;
  final String? newValue;
  final DateTime? createdAt;
  final TaskPerson? user;

  factory TaskHistoryEntry.fromJson(Map<String, dynamic> json) {
    return TaskHistoryEntry(
      id: _readInt(json['id'], 'history.id'),
      taskId: _readInt(json['task_id'], 'history.task_id'),
      userId: json['user_id'] == null
          ? null
          : _readInt(json['user_id'], 'history.user_id'),
      action: _readString(json['action'], 'history.action'),
      oldValue: _readOptionalString(json['old_value'], 'history.old_value'),
      newValue: _readOptionalString(json['new_value'], 'history.new_value'),
      createdAt: _readDateTime(json['created_at'], 'history.created_at'),
      user: _readOptionalObject(
        json['user'],
        'history.user',
        TaskPerson.fromJson,
      ),
    );
  }
}

class ManagedTask {
  const ManagedTask({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdBy,
    required this.departmentId,
    this.dueDate,
    this.creator,
    this.department,
    this.assignments = const [],
    this.commentsCount,
    this.attachmentsCount,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime? dueDate;
  final int createdBy;
  final int departmentId;
  final TaskPerson? creator;
  final TaskDepartment? department;
  final List<TaskAssignment> assignments;
  final int? commentsCount;
  final int? attachmentsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TaskAssignment? get responsibleAssignee {
    for (final assignment in assignments) {
      if (assignment.isResponsible) {
        return assignment;
      }
    }
    return null;
  }

  factory ManagedTask.fromJson(Map<String, dynamic> json) {
    final assignmentsValue = json['assignments'];
    if (assignmentsValue != null && assignmentsValue is! List) {
      throw const FormatException(
        'The task assignments have an invalid format.',
      );
    }
    final assignments = assignmentsValue == null
        ? const <TaskAssignment>[]
        : (assignmentsValue as List)
              .map(
                (item) => TaskAssignment.fromJson(
                  _readObject(item, 'task assignment'),
                ),
              )
              .toList(growable: false);

    return ManagedTask(
      id: _readInt(json['id'], 'task.id'),
      title: _readString(json['title'], 'task.title'),
      description: _readString(json['description'], 'task.description'),
      status: TaskStatus.parse(json['status']),
      priority: TaskPriority.parse(json['priority']),
      dueDate: _readDateTime(json['due_date'], 'task.due_date'),
      createdBy: _readInt(json['created_by'], 'task.created_by'),
      departmentId: _readInt(json['department_id'], 'task.department_id'),
      creator: _readOptionalObject(
        json['creator'],
        'task.creator',
        TaskPerson.fromJson,
      ),
      department: _readOptionalObject(
        json['department'],
        'task.department',
        TaskDepartment.fromJson,
      ),
      assignments: assignments,
      commentsCount: _readOptionalInt(
        json['comments_count'],
        'task.comments_count',
      ),
      attachmentsCount: _readOptionalInt(
        json['attachments_count'],
        'task.attachments_count',
      ),
      createdAt: _readDateTime(json['created_at'], 'task.created_at'),
      updatedAt: _readDateTime(json['updated_at'], 'task.updated_at'),
    );
  }
}

List<ManagedTask> filterTasks(
  Iterable<ManagedTask> tasks, {
  String query = '',
  TaskStatus? status,
  TaskPriority? priority,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return tasks
      .where(
        (task) =>
            (normalizedQuery.isEmpty ||
                task.title.toLowerCase().contains(normalizedQuery)) &&
            (status == null || task.status == status) &&
            (priority == null || task.priority == priority),
      )
      .toList(growable: false);
}

bool canManageTasks(AuthUser user) =>
    user.role == AppRole.admin || user.role == AppRole.departmentManager;

bool canCreateTasks(AuthUser user) =>
    user.role == AppRole.admin ||
    (user.role == AppRole.departmentManager && user.department != null);

bool canUpdateTaskStatus(AuthUser user, ManagedTask task) {
  if (user.role == AppRole.admin || user.role == AppRole.departmentManager) {
    return true;
  }
  return user.role == AppRole.employee &&
      task.assignments.any((assignment) => assignment.userId == user.id);
}

bool canAccessTaskCollaboration(AuthUser user, ManagedTask task) {
  if (user.role == AppRole.admin) {
    return true;
  }
  if (user.department?.id != task.departmentId) {
    return false;
  }
  if (user.role == AppRole.departmentManager) {
    return true;
  }
  return user.role == AppRole.employee &&
      task.assignments.any((assignment) => assignment.userId == user.id);
}

const Map<TaskStatus, List<TaskStatus>> taskStatusTransitions = {
  TaskStatus.pending: [
    TaskStatus.inProgress,
    TaskStatus.onHold,
    TaskStatus.cancelled,
  ],
  TaskStatus.inProgress: [
    TaskStatus.onHold,
    TaskStatus.completed,
    TaskStatus.cancelled,
    TaskStatus.pending,
  ],
  TaskStatus.onHold: [
    TaskStatus.inProgress,
    TaskStatus.cancelled,
    TaskStatus.pending,
  ],
  TaskStatus.completed: [TaskStatus.inProgress, TaskStatus.pending],
  TaskStatus.cancelled: [TaskStatus.pending, TaskStatus.inProgress],
};

Map<String, dynamic> _readObject(Object? value, String field) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  throw FormatException('The response contains an invalid $field.');
}

T? _readOptionalObject<T>(
  Object? value,
  String field,
  T Function(Map<String, dynamic>) parse,
) {
  return value == null ? null : parse(_readObject(value, field));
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

int? _readOptionalInt(Object? value, String field) =>
    value == null ? null : _readInt(value, field);

String _readString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
}

String? _readOptionalString(Object? value, String field) =>
    value == null ? null : _readString(value, field);

bool _readBool(Object? value, String field) {
  if (value is bool) {
    return value;
  }
  throw FormatException('The response contains an invalid $field.');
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
