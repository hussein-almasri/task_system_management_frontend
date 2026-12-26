import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/task.dart';
import '../models/task_collaboration.dart';

abstract interface class TaskManagementRepository {
  Future<TaskPage> getTasks({
    int page = 1,
    int perPage = 15,
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
    int? assignedTo,
    bool? overdue,
    String? sortBy,
    String? sortDirection,
  });
  Future<ManagedTask> getTask(int id);
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  });
  Future<List<ManagedTask>> getUpcomingTasks();
  Future<List<TaskComment>> getComments(int taskId);
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  });
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  });
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  });
  Future<List<TaskAttachment>> getAttachments(int taskId);
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  });
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  });
  Future<List<TaskAssignment>> getAssignments(int taskId);
  Future<List<TaskHistoryEntry>> getHistory(int taskId);
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  });
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  });
  Future<void> deleteTask(int id);
  Future<ManagedTask> updateStatus(int id, TaskStatus status);
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  });
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  });
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  });
  Future<ArchiveDetail> getArchiveDetail(int archiveId);
  Future<ManagedTask> restoreTask(int id);
  Future<void> forceArchiveTask(int id);
}

class LaravelTaskManagementRepository implements TaskManagementRepository {
  LaravelTaskManagementRepository(this._api, {this.downloadDirectory});

  final ApiRequester _api;
  final Directory? downloadDirectory;

  static const maxAttachmentBytes = 10 * 1024 * 1024;
  static const allowedAttachmentExtensions = {
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'csv',
    'txt',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'zip',
  };

  @override
  Future<TaskPage> getTasks({
    int page = 1,
    int perPage = 15,
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
    int? assignedTo,
    bool? overdue,
    String? sortBy,
    String? sortDirection,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (search != null) query['search'] = search;
    if (status != null) query['status'] = status.apiValue;
    if (priority != null) query['priority'] = priority.apiValue;
    if (assignedTo != null) query['assigned_to'] = assignedTo;
    if (overdue != null) query['overdue'] = overdue;
    if (sortBy != null) query['sort_by'] = sortBy;
    if (sortDirection != null) query['sort_direction'] = sortDirection;

    final response = await _api.get(ApiEndpoints.tasks, query: query);
    final body = response.data;
    if (body is! Map || body['data'] is! List || body['meta'] is! Map) {
      throw FormatException('The tasks response has an invalid format.');
    }
    final tasks = (body['data'] as List)
        .map((item) => ManagedTask.fromJson(_readObject(item, 'tasks')))
        .toList(growable: false);
    final meta = body['meta'] as Map<String, dynamic>;
    return TaskPage(
      tasks: tasks,
      currentPage: meta['current_page'] as int,
      lastPage: meta['last_page'] as int,
      perPage: meta['per_page'] as int,
      total: meta['total'] as int,
    );
  }

  @override
  Future<ManagedTask> getTask(int id) async {
    final response = await _api.get(ApiEndpoints.task(id));
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
  }

  @override
  Future<List<TaskComment>> getComments(int taskId) async {
    final response = await _api.get(ApiEndpoints.taskComments(taskId));
    return _readCollection(response, TaskComment.fromJson, 'task comments');
  }

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) async {
    final response = await _api.post(
      ApiEndpoints.taskComments(taskId),
      data: {'comment': comment},
    );
    return TaskComment.fromJson(_readResource(response.data, 'task comment'));
  }

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) async {
    final response = await _api.patch(
      ApiEndpoints.taskComment(taskId, commentId),
      data: {'comment': comment},
    );
    return TaskComment.fromJson(_readResource(response.data, 'task comment'));
  }

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) async {
    await _api.delete(ApiEndpoints.taskComment(taskId, commentId));
  }

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async {
    final response = await _api.get(ApiEndpoints.taskAttachments(taskId));
    return _readCollection(response, TaskAttachment.fromJson, 'attachments');
  }

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final response = await _api.upload(
      ApiEndpoints.taskAttachments(taskId),
      formData,
      onSendProgress: onSendProgress,
    );
    return TaskAttachment.fromJson(
      _readResource(response.data, 'task attachment'),
    );
  }

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) async {
    final directory =
        downloadDirectory ?? await getApplicationDocumentsDirectory();
    final taskDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}task_attachments'
      '${Platform.pathSeparator}$taskId'
      '${Platform.pathSeparator}${attachment.id}',
    );
    await taskDirectory.create(recursive: true);
    final fileName = _safeFileName(attachment.fileName, attachment.id);
    final savePath = '${taskDirectory.path}${Platform.pathSeparator}$fileName';
    await _api.download(
      ApiEndpoints.taskAttachmentDownload(taskId, attachment.id),
      savePath: savePath,
      onReceiveProgress: onReceiveProgress,
    );
    return DownloadedTaskAttachment(path: savePath, fileName: fileName);
  }

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) async {
    final response = await _api.get(ApiEndpoints.taskAssignments(taskId));
    return _readCollection(response, TaskAssignment.fromJson, 'assignments');
  }

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async {
    final response = await _api.get(ApiEndpoints.taskHistory(taskId));
    return _readCollection(response, TaskHistoryEntry.fromJson, 'task history');
  }

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async {
    final data = <String, Object?>{
      'title': title,
      'description': description,
      'priority': priority.apiValue,
      'due_date': _formatDate(dueDate),
    };
    if (departmentId != null) {
      data['department_id'] = departmentId;
    }
    final response = await _api.post(ApiEndpoints.tasks, data: data);
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
  }

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) async {
    final data = <String, Object?>{
      'title': title,
      'description': description,
      'priority': priority.apiValue,
      'due_date': _formatDate(dueDate),
    };
    if (departmentId != null) {
      data['department_id'] = departmentId;
    }
    final response = await _api.put(ApiEndpoints.task(id), data: data);
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
  }

  @override
  Future<void> deleteTask(int id) async {
    await _api.delete(ApiEndpoints.task(id));
  }

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async {
    final response = await _api.patch(
      ApiEndpoints.taskStatus(id),
      data: {'status': status.apiValue},
    );
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
  }

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) async {
    final response = await _api.post(
      ApiEndpoints.taskAssignments(taskId),
      data: {'user_ids': userIds, 'responsible_user_id': responsibleUserId},
    );
    return _readCollection(response, TaskAssignment.fromJson, 'assignments');
  }

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) async {
    final response = await _api.delete(ApiEndpoints.taskAssignment(taskId, userId));
    return _readCollection(response, TaskAssignment.fromJson, 'assignments');
  }

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) async {
    final query = <String, dynamic>{};
    if (search != null) query['search'] = search;
    if (status != null) query['status'] = status;
    if (priority != null) query['priority'] = priority;
    if (sourceDepartmentId != null) query['source_department_id'] = sourceDepartmentId;

    final response = await _api.get(ApiEndpoints.taskArchives, query: query);
    return _readCollection(response, Archive.fromJson, 'archives');
  }

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) async {
    final response = await _api.get(ApiEndpoints.taskArchive(archiveId));
    return ArchiveDetail.fromJson(_readResource(response.data, 'archive'));
  }

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async {
    final query = <String, dynamic>{};
    if (search != null) query['search'] = search;
    if (status != null) query['status'] = status.apiValue;
    if (priority != null) query['priority'] = priority.apiValue;

    final response = await _api.get(ApiEndpoints.tasksTrash, query: query);
    return _readCollection(response, ManagedTask.fromJson, 'tasks');
  }

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async {
    final response = await _api.get(ApiEndpoints.tasksUpcoming);
    return _readCollection(response, ManagedTask.fromJson, 'tasks');
  }

  @override
  Future<ManagedTask> restoreTask(int id) async {
    final response = await _api.patch(
      ApiEndpoints.taskRestore(id),
    );
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
  }

  @override
  Future<void> forceArchiveTask(int id) async {
    await _api.delete(ApiEndpoints.taskForceArchive(id));
    // Backend returns archive metadata (archive_id, archived_at), not a task.
    // The return value is not used by callers; the UI refreshes via _load().
  }

  static List<T> _readCollection<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic>) parse,
    String resourceName,
  ) {
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw FormatException(
        'The $resourceName response has an invalid format.',
      );
    }
    return (body['data'] as List)
        .map((item) => parse(_readObject(item, resourceName)))
        .toList(growable: false);
  }

  static Map<String, dynamic> _readResource(
    Object? response,
    String resourceName,
  ) {
    if (response is Map && response['data'] is Map) {
      return _readObject(response['data'], resourceName);
    }
    throw FormatException('The $resourceName response has an invalid format. response=$response');
  }

  static Map<String, dynamic> _readObject(Object? value, String field) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw FormatException('The $field response contains an invalid item.');
  }

  static String _safeFileName(String fileName, int attachmentId) {
    final safeName = fileName
        .replaceAll(RegExp(r'[\x00-\x1F<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'^\.+'), '')
        .trim();
    return safeName.isEmpty ? 'attachment-$attachmentId' : safeName;
  }

  static String? _formatDate(DateTime? date) {
    if (date == null) {
      return null;
    }
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

