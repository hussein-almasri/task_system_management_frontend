class TaskComment {
  const TaskComment({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.comment,
    this.createdAt,
    this.user,
  });

  final int id;
  final int taskId;
  final int userId;
  final String comment;
  final DateTime? createdAt;
  final TaskCommentAuthor? user;

  factory TaskComment.fromJson(Map<String, dynamic> json) {
    return TaskComment(
      id: _readInt(json['id'], 'comment.id'),
      taskId: _readInt(json['task_id'], 'comment.task_id'),
      userId: _readInt(json['user_id'], 'comment.user_id'),
      comment: _readString(json['comment'], 'comment.comment'),
      createdAt: _readDateTime(json['created_at'], 'comment.created_at'),
      user: _readOptionalObject(
        json['user'],
        'comment.user',
        TaskCommentAuthor.fromJson,
      ),
    );
  }
}

class TaskCommentAuthor {
  const TaskCommentAuthor({required this.id, required this.name});

  final int id;
  final String name;

  factory TaskCommentAuthor.fromJson(Map<String, dynamic> json) {
    return TaskCommentAuthor(
      id: _readInt(json['id'], 'comment.user.id'),
      name: _readString(json['name'], 'comment.user.name'),
    );
  }
}

class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.taskId,
    required this.uploadedBy,
    required this.fileName,
    required this.fileSize,
    this.mimeType,
    this.createdAt,
    this.uploader,
  });

  final int id;
  final int taskId;
  final int uploadedBy;
  final String fileName;
  final String? mimeType;
  final int fileSize;
  final DateTime? createdAt;
  final TaskAttachmentUploader? uploader;

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      id: _readInt(json['id'], 'attachment.id'),
      taskId: _readInt(json['task_id'], 'attachment.task_id'),
      uploadedBy: _readInt(json['uploaded_by'], 'attachment.uploaded_by'),
      fileName: _readString(json['file_name'], 'attachment.file_name'),
      mimeType: _readOptionalString(json['mime_type'], 'attachment.mime_type'),
      fileSize: _readInt(json['file_size'], 'attachment.file_size'),
      createdAt: _readDateTime(json['created_at'], 'attachment.created_at'),
      uploader: _readOptionalObject(
        json['uploader'],
        'attachment.uploader',
        TaskAttachmentUploader.fromJson,
      ),
    );
  }
}

class TaskAttachmentUploader {
  const TaskAttachmentUploader({required this.id, required this.name});

  final int id;
  final String name;

  factory TaskAttachmentUploader.fromJson(Map<String, dynamic> json) {
    return TaskAttachmentUploader(
      id: _readInt(json['id'], 'attachment.uploader.id'),
      name: _readString(json['name'], 'attachment.uploader.name'),
    );
  }
}

class DownloadedTaskAttachment {
  const DownloadedTaskAttachment({required this.path, required this.fileName});

  final String path;
  final String fileName;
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

T? _readOptionalObject<T>(
  Object? value,
  String field,
  T Function(Map<String, dynamic>) parse,
) {
  if (value == null) {
    return null;
  }
  if (value is Map) {
    return parse(Map<String, dynamic>.from(value));
  }
  throw FormatException('The response contains an invalid $field.');
}
