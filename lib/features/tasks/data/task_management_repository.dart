import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/task.dart';

abstract interface class TaskManagementRepository {
  Future<List<ManagedTask>> getTasks();
  Future<ManagedTask> getTask(int id);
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
}

class LaravelTaskManagementRepository implements TaskManagementRepository {
  LaravelTaskManagementRepository(this._api);

  final ApiRequester _api;

  @override
  Future<List<ManagedTask>> getTasks() async {
    final response = await _api.get(ApiEndpoints.tasks);
    return _readCollection(response, ManagedTask.fromJson, 'tasks');
  }

  @override
  Future<ManagedTask> getTask(int id) async {
    final response = await _api.get(ApiEndpoints.task(id));
    return ManagedTask.fromJson(_readResource(response.data, 'task'));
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
    throw FormatException('The $resourceName response has an invalid format.');
  }

  static Map<String, dynamic> _readObject(Object? value, String field) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw FormatException('The $field response contains an invalid item.');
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
