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

  static String? parseNullable(Object? value) {
    if (value == null) return null;
    for (final status in values) {
      if (status.apiValue == value) {
        return status.apiValue;
      }
    }
    return null;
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

  static String? parseNullable(Object? value) {
    if (value == null) return null;
    for (final priority in values) {
      if (priority.apiValue == value) {
        return priority.apiValue;
      }
    }
    return null;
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
    this.completedAt,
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
  final DateTime? completedAt;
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

  bool get isCompleted => status == TaskStatus.completed;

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
      completedAt: _readDateTime(json['completed_at'], 'task.completed_at'),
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

class TaskPage {
  const TaskPage({
    required this.tasks,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<ManagedTask> tasks;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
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
        (task) => (
              normalizedQuery.isEmpty ||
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

// Archive models for task archiving API

class Archive {
  const Archive({
    required this.id,
    required this.sourceTaskId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.sourceCreatedBy,
    required this.creatorName,
    required this.sourceDepartmentId,
    required this.departmentName,
    required this.taskCreatedAt,
    required this.taskUpdatedAt,
    required this.taskDeletedAt,
    required this.archiverUserId,
    required this.archiverName,
    required this.archiverRole,
    required this.archivedAt,
    required this.history,
    required this.assignments,
    required this.comments,
    required this.attachments,
  });

  final int id;
  final int sourceTaskId;
  final String title;
  final String description;
  final String status;
  final String priority;
  final DateTime? dueDate;
  final int sourceCreatedBy;
  final String creatorName;
  final int? sourceDepartmentId;
  final String departmentName;
  final DateTime? taskCreatedAt;
  final DateTime? taskUpdatedAt;
  final DateTime? taskDeletedAt;
  final int archiverUserId;
  final String archiverName;
  final String archiverRole;
  final DateTime? archivedAt;
  final List<ArchiveHistoryEntry> history;
  final List<ArchiveAssignment> assignments;
  final List<ArchiveComment> comments;
  final List<ArchiveAttachment> attachments;

  factory Archive.fromJson(Map<String, dynamic> json) => Archive(
    id: _readInt(json['id'], 'archive.id'),
    sourceTaskId: _readInt(json['source_task_id'], 'archive.source_task_id'),
    title: _readString(json['title'], 'archive.title'),
    description: _readString(json['description'], 'archive.description'),
    status: _readString(json['status'], 'archive.status'),
    priority: _readString(json['priority'], 'archive.priority'),
    dueDate: _readDateTime(json['due_date'], 'archive.due_date'),
    sourceCreatedBy: _readInt(json['source_created_by'], 'archive.source_created_by'),
    creatorName: _readOptionalString(json['creator']?['name'], 'archive.creator.name') ?? '',
    sourceDepartmentId: _readOptionalInt(json['source_department_id'], 'archive.source_department_id'),
    departmentName: _readString(json['department_name'], 'archive.department_name'),
    taskCreatedAt: _readDateTime(json['task_created_at'], 'archive.task_created_at'),
    taskUpdatedAt: _readDateTime(json['task_updated_at'], 'archive.task_updated_at'),
    taskDeletedAt: _readDateTime(json['task_deleted_at'], 'archive.task_deleted_at'),
    archiverUserId: _readInt(json['archiver_user_id'], 'archive.archiver_user_id'),
    archiverName: _readOptionalString(json['archiver']?['name'], 'archive.archiver.name') ?? '',
    archiverRole: _readOptionalString(json['archiver']?['role'], 'archive.archiver.role') ?? '',
    archivedAt: _readDateTime(json['archived_at'], 'archive.archived_at'),
    history: _readArchiveHistory(json['history']),
    assignments: _readArchiveAssignments(json['assignments']),
    comments: _readArchiveComments(json['comments']),
    attachments: _readArchiveAttachments(json['attachments']),
  );
}

class ArchiveHistoryEntry {
  const ArchiveHistoryEntry({
    required this.id,
    required this.taskId,
    required this.sequence,
    required this.sourceUserId,
    this.actorName,
    this.actorEmail,
    this.actorRole,
    required this.action,
    this.oldValue,
    this.newValue,
    required this.eventCreatedAt,
  });

  final int id;
  final int taskId;
  final int sequence;
  final int? sourceUserId;
  final String? actorName;
  final String? actorEmail;
  final String? actorRole;
  final String action;
  final String? oldValue;
  final String? newValue;
  final DateTime? eventCreatedAt;

  factory ArchiveHistoryEntry.fromJson(Map<String, dynamic> json) => ArchiveHistoryEntry(
    id: _readInt(json['id'], 'history_entry.id'),
    taskId: _readInt(json['task_id'], 'history_entry.task_id'),
    sequence: _readInt(json['sequence'], 'history_entry.sequence'),
    sourceUserId: _readOptionalInt(json['source_user_id'], 'history_entry.source_user_id'),
    actorName: _readOptionalString(json['actor_name'], 'history_entry.actor_name'),
    actorEmail: _readOptionalString(json['actor_email'], 'history_entry.actor_email'),
    actorRole: _readOptionalString(json['actor_role'], 'history_entry.actor_role'),
    action: _readString(json['action'], 'history_entry.action'),
    oldValue: _readOptionalString(json['old_value'], 'history_entry.old_value'),
    newValue: _readOptionalString(json['new_value'], 'history_entry.new_value'),
    eventCreatedAt: _readDateTime(json['event_created_at'], 'history_entry.event_created_at'),
  );
}

class ArchiveAssignment {
  const ArchiveAssignment({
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

  factory ArchiveAssignment.fromJson(Map<String, dynamic> json) => ArchiveAssignment(
    id: _readInt(json['id'], 'assignment.id'),
    userId: _readInt(json['user_id'], 'assignment.user_id'),
    isResponsible: _readBool(json['is_responsible'], 'assignment.is_responsible'),
    user: _readOptionalObject(
      json['user'],
      'assignment.user',
      TaskPerson.fromJson,
    ),
    assignedAt: _readDateTime(json['assigned_at'], 'assignment.assigned_at'),
  );
}

class ArchiveComment {
  const ArchiveComment({
    required this.id,
    required this.taskId,
    required this.sourceCommentId,
    required this.sourceUserId,
    required this.authorName,
    required this.authorRole,
    required this.comment,
    required this.commentCreatedAt,
    required this.commentUpdatedAt,
    this.commentDeletedAt,
  });

  final int id;
  final int taskId;
  final int sourceCommentId;
  final int sourceUserId;
  final String authorName;
  final String authorRole;
  final String comment;
  final DateTime? commentCreatedAt;
  final DateTime? commentUpdatedAt;
  final DateTime? commentDeletedAt;

  factory ArchiveComment.fromJson(Map<String, dynamic> json) => ArchiveComment(
    id: _readInt(json['id'], 'comment.id'),
    taskId: _readInt(json['task_id'], 'comment.task_id'),
    sourceCommentId: _readInt(json['source_comment_id'], 'comment.source_comment_id'),
    sourceUserId: _readInt(json['source_user_id'], 'comment.source_user_id'),
    authorName: _readString(json['author_name'], 'comment.author_name'),
    authorRole: _readString(json['author_role'], 'comment.author_role'),
    comment: _readString(json['comment'], 'comment.comment'),
    commentCreatedAt: _readDateTime(json['comment_created_at'], 'comment.comment_created_at'),
    commentUpdatedAt: _readDateTime(json['comment_updated_at'], 'comment.comment_updated_at'),
    commentDeletedAt: _readDateTime(json['comment_deleted_at'], 'comment.comment_deleted_at'),
  );
}

class ArchiveAttachment {
  const ArchiveAttachment({
    required this.id,
    required this.sourceAttachmentId,
    required this.sourceTaskId,
    required this.sourceUserId,
    required this.uploaderName,
    required this.uploaderEmail,
    required this.uploaderRole,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.attachmentCreatedAt,
    required this.cleanupStatus,
    required this.cleanupAttempts,
    required this.cleanupAttemptedAt,
    required this.cleanupCompletedAt,
  });

  final int id;
  final int sourceAttachmentId;
  final int sourceTaskId;
  final int sourceUserId;
  final String uploaderName;
  final String uploaderEmail;
  final String uploaderRole;
  final String fileName;
  final String? fileType;
  final int? fileSize;
  final DateTime? attachmentCreatedAt;
  final String cleanupStatus;
  final int cleanupAttempts;
  final DateTime? cleanupAttemptedAt;
  final DateTime? cleanupCompletedAt;

  factory ArchiveAttachment.fromJson(Map<String, dynamic> json) => ArchiveAttachment(
    id: _readInt(json['id'], 'attachment.id'),
    sourceAttachmentId: _readInt(json['source_attachment_id'], 'attachment.source_attachment_id'),
    sourceTaskId: _readInt(json['source_task_id'], 'attachment.source_task_id'),
    sourceUserId: _readInt(json['source_user_id'], 'attachment.source_user_id'),
    uploaderName: _readString(json['uploader_name'], 'attachment.uploader_name'),
    uploaderEmail: _readString(json['uploader_email'], 'attachment.uploader_email'),
    uploaderRole: _readString(json['uploader_role'], 'attachment.uploader_role'),
    fileName: _readString(json['file_name'], 'attachment.file_name'),
    fileType: _readOptionalString(json['file_type'], 'attachment.file_type'),
    fileSize: _readOptionalInt(json['file_size'], 'attachment.file_size'),
    attachmentCreatedAt: _readDateTime(json['attachment_created_at'], 'attachment.attachment_created_at'),
    cleanupStatus: _readString(json['cleanup_status'], 'attachment.cleanup_status'),
    cleanupAttempts: _readInt(json['cleanup_attempts'], 'attachment.cleanup_attempts'),
    cleanupAttemptedAt: _readDateTime(json['cleanup_attempted_at'], 'attachment.cleanup_attempted_at'),
    cleanupCompletedAt: _readDateTime(json['cleanup_completed_at'], 'attachment.cleanup_completed_at'),
  );
}

class ArchiveDetail {
  const ArchiveDetail({
    required this.archive,
    required this.loadedHistory,
    required this.loadedAssignments,
    required this.loadedComments,
    required this.loadedAttachments,
  });

  final Archive archive;
  final List<ArchiveHistoryEntry> loadedHistory;
  final List<ArchiveAssignment> loadedAssignments;
  final List<ArchiveComment> loadedComments;
  final List<ArchiveAttachment> loadedAttachments;

  factory ArchiveDetail.fromJson(Map<String, dynamic> json) => ArchiveDetail(
    archive: Archive.fromJson(json),
    loadedHistory: _readArchiveHistory(json['history']),
    loadedAssignments: _readArchiveAssignments(json['assignments']),
    loadedComments: _readArchiveComments(json['comments']),
    loadedAttachments: _readArchiveAttachments(json['attachments']),
  );
}

List<ArchiveHistoryEntry> _readArchiveHistory(
        Object? json) =>
    (json != null && json is List)
        ? json.map((e) => ArchiveHistoryEntry.fromJson(e as Map<String, dynamic>)).toList(growable: false)
        : [];

List<ArchiveAssignment> _readArchiveAssignments(
        Object? json) =>
    (json != null && json is List)
        ? json.map((e) => ArchiveAssignment.fromJson(e as Map<String, dynamic>)).toList(growable: false)
        : [];

List<ArchiveComment> _readArchiveComments(
        Object? json) =>
    (json != null && json is List)
        ? json.map((e) => ArchiveComment.fromJson(e as Map<String, dynamic>)).toList(growable: false)
        : [];

List<ArchiveAttachment> _readArchiveAttachments(
        Object? json) =>
    (json != null && json is List)
        ? json.map((e) => ArchiveAttachment.fromJson(e as Map<String, dynamic>)).toList(growable: false)
        : [];