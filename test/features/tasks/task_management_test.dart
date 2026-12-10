import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';

void main() {
  group('ManagedTask', () {
    test(
      'parses task, relationship, assignment, and history resource fields',
      () {
        final task = ManagedTask.fromJson(_taskJson());

        expect(task.id, 42);
        expect(task.title, 'Prepare release');
        expect(task.status, TaskStatus.inProgress);
        expect(task.priority, TaskPriority.high);
        expect(task.creator?.name, 'Amina Admin');
        expect(task.department?.name, 'Engineering');
        expect(task.responsibleAssignee?.user?.email, 'employee@example.test');
        expect(task.dueDate, DateTime.parse('2026-04-15T00:00:00.000000Z'));

        final history = TaskHistoryEntry.fromJson({
          'id': 8,
          'task_id': 42,
          'user_id': 1,
          'action': 'status_changed',
          'old_value': 'pending',
          'new_value': 'in_progress',
          'created_at': '2026-04-15T09:00:00.000000Z',
          'user': {'id': 1, 'name': 'Amina Admin'},
        });
        expect(history.oldValue, 'pending');
        expect(history.user?.name, 'Amina Admin');
      },
    );

    test('rejects invalid IDs, status, and priority', () {
      final invalidId = _taskJson()..['id'] = '42';
      final invalidStatus = _taskJson()..['status'] = 'blocked';
      final invalidPriority = _taskJson()..['priority'] = 'critical';

      for (final json in [invalidId, invalidStatus, invalidPriority]) {
        expect(
          () => ManagedTask.fromJson(json),
          throwsA(isA<FormatException>()),
        );
      }
    });

    test('filters tasks by title, status, and priority', () {
      final release = ManagedTask.fromJson(_taskJson());
      final planning = ManagedTask.fromJson(
        _taskJson(
          id: 43,
          title: 'Plan quarterly goals',
          status: 'pending',
          priority: 'medium',
          assignments: const [],
        ),
      );

      expect(filterTasks([release, planning], query: 'RELEASE'), [release]);
      expect(filterTasks([release, planning], status: TaskStatus.pending), [
        planning,
      ]);
      expect(
        filterTasks(
          [release, planning],
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
        ),
        [release],
      );
    });

    test('applies task action visibility by authenticated role', () {
      final task = ManagedTask.fromJson(_taskJson());
      const admin = AuthUser(
        id: 1,
        name: 'Admin',
        email: 'admin@example.test',
        role: AppRole.admin,
        department: null,
      );
      const manager = AuthUser(
        id: 2,
        name: 'Manager',
        email: 'manager@example.test',
        role: AppRole.departmentManager,
        department: DepartmentProfile(id: 7, name: 'Engineering'),
      );
      const assignedEmployee = AuthUser(
        id: 13,
        name: 'Employee',
        email: 'employee@example.test',
        role: AppRole.employee,
        department: DepartmentProfile(id: 7, name: 'Engineering'),
      );
      const otherEmployee = AuthUser(
        id: 14,
        name: 'Other Employee',
        email: 'other@example.test',
        role: AppRole.employee,
        department: DepartmentProfile(id: 7, name: 'Engineering'),
      );

      expect(canManageTasks(admin), isTrue);
      expect(canCreateTasks(manager), isTrue);
      expect(canCreateTasks(otherEmployee), isFalse);
      expect(canUpdateTaskStatus(assignedEmployee, task), isTrue);
      expect(canUpdateTaskStatus(otherEmployee, task), isFalse);
    });
  });

  group('LaravelTaskManagementRepository', () {
    test('parses collection and detail resources without pagination', () async {
      final api = _RecordingApiRequester()
        ..response = {
          'data': [_taskJson()],
        };
      final repository = LaravelTaskManagementRepository(api);

      expect((await repository.getTasks()).single.id, 42);
      expect(api.path, ApiEndpoints.tasks);

      api.response = {'data': _taskJson()};
      expect((await repository.getTask(42)).title, 'Prepare release');
      expect(api.path, ApiEndpoints.task(42));
    });

    test(
      'uses the existing create, update, status, delete, and assignment APIs',
      () async {
        final api = _RecordingApiRequester()..response = {'data': _taskJson()};
        final repository = LaravelTaskManagementRepository(api);

        await repository.createTask(
          title: 'Prepare release',
          description: 'Finish the checklist.',
          priority: TaskPriority.high,
          dueDate: DateTime(2026, 4, 15),
          departmentId: 7,
        );
        expect(api.path, ApiEndpoints.tasks);
        expect(api.method, 'POST');
        expect(api.data, {
          'title': 'Prepare release',
          'description': 'Finish the checklist.',
          'priority': 'high',
          'due_date': '2026-04-15',
          'department_id': 7,
        });

        await repository.createTask(
          title: 'Department task',
          description: 'Complete department work.',
          priority: TaskPriority.medium,
          dueDate: null,
          departmentId: null,
        );
        expect(api.data, {
          'title': 'Department task',
          'description': 'Complete department work.',
          'priority': 'medium',
          'due_date': null,
        });

        await repository.updateTask(
          id: 42,
          title: 'Prepare release',
          description: 'Finish the checklist.',
          priority: TaskPriority.high,
          dueDate: null,
        );
        expect(api.path, ApiEndpoints.task(42));
        expect(api.method, 'PUT');
        expect(api.data, {
          'title': 'Prepare release',
          'description': 'Finish the checklist.',
          'priority': 'high',
          'due_date': null,
        });

        await repository.updateStatus(42, TaskStatus.completed);
        expect(api.path, ApiEndpoints.taskStatus(42));
        expect(api.method, 'PATCH');
        expect(api.data, {'status': 'completed'});

        api.response = {
          'data': [
            {
              'id': 4,
              'user_id': 13,
              'user': {
                'id': 13,
                'name': 'Jordan Employee',
                'email': 'employee@example.test',
              },
              'is_responsible': true,
              'assigned_at': '2026-04-15T09:00:00.000000Z',
            },
          ],
        };
        final assignments = await repository.assignUsers(
          taskId: 42,
          userIds: [13],
          responsibleUserId: 13,
        );
        expect(api.path, ApiEndpoints.taskAssignments(42));
        expect(api.method, 'POST');
        expect(api.data, {
          'user_ids': [13],
          'responsible_user_id': 13,
        });
        expect(assignments.single.isResponsible, isTrue);

        await repository.deleteTask(42);
        expect(api.path, ApiEndpoints.task(42));
        expect(api.method, 'DELETE');
      },
    );

    test('parses assignment and history collections', () async {
      final api = _RecordingApiRequester()
        ..response = {
          'data': [
            {
              'id': 4,
              'user_id': 13,
              'user': {
                'id': 13,
                'name': 'Jordan Employee',
                'email': 'employee@example.test',
              },
              'is_responsible': true,
              'assigned_at': null,
            },
          ],
        };
      final repository = LaravelTaskManagementRepository(api);

      expect((await repository.getAssignments(42)).single.userId, 13);
      expect(api.path, ApiEndpoints.taskAssignments(42));

      api.response = {
        'data': [
          {
            'id': 8,
            'task_id': 42,
            'user_id': null,
            'action': 'task_created',
            'old_value': null,
            'new_value': null,
            'created_at': null,
            'user': null,
          },
        ],
      };
      expect((await repository.getHistory(42)).single.action, 'task_created');
      expect(api.path, ApiEndpoints.taskHistory(42));
    });

    test('rejects a malformed task collection', () async {
      final api = _RecordingApiRequester()..response = {'tasks': []};
      final repository = LaravelTaskManagementRepository(api);

      await expectLater(repository.getTasks(), throwsFormatException);
    });
  });
}

Map<String, dynamic> _taskJson({
  int id = 42,
  String title = 'Prepare release',
  String status = 'in_progress',
  String priority = 'high',
  List<Map<String, dynamic>>? assignments,
}) {
  return {
    'id': id,
    'title': title,
    'description': 'Finish the release checklist.',
    'status': status,
    'priority': priority,
    'due_date': '2026-04-15T00:00:00.000000Z',
    'created_by': 1,
    'department_id': 7,
    'creator': {'id': 1, 'name': 'Amina Admin'},
    'department': {'id': 7, 'name': 'Engineering'},
    if (assignments != null)
      'assignments': assignments
    else
      'assignments': [
        {
          'id': 4,
          'user_id': 13,
          'user': {
            'id': 13,
            'name': 'Jordan Employee',
            'email': 'employee@example.test',
          },
          'is_responsible': true,
          'assigned_at': '2026-04-15T09:00:00.000000Z',
        },
      ],
    'comments_count': 2,
    'attachments_count': 1,
    'created_at': '2026-04-10T09:00:00.000000Z',
    'updated_at': '2026-04-15T09:00:00.000000Z',
  };
}

class _RecordingApiRequester implements ApiRequester {
  Object? response;
  String? method;
  String? path;
  Object? data;

  Response<dynamic> _makeResponse(String requestMethod, String requestPath) {
    method = requestMethod;
    path = requestPath;
    return Response<dynamic>(
      requestOptions: RequestOptions(path: requestPath),
      data: response,
      statusCode: 200,
    );
  }

  @override
  Future<Response<dynamic>> get(String path) async =>
      _makeResponse('GET', path);

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) async {
    this.data = data;
    return _makeResponse('POST', path);
  }

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) async {
    this.data = data;
    return _makeResponse('PUT', path);
  }

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) async {
    this.data = data;
    return _makeResponse('PATCH', path);
  }

  @override
  Future<Response<dynamic>> delete(String path) async =>
      _makeResponse('DELETE', path);
}
