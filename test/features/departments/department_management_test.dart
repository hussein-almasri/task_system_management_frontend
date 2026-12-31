import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/features/departments/data/department_repository.dart';
import 'package:task_system_management_frontend/features/departments/models/department.dart';

void main() {
  test(
    'department parser reads resource values including nullable description',
    () {
      final department = Department.fromJson({
        'id': 7,
        'name': 'Engineering',
        'description': 'Builds products.',
        'employees_count': 3,
        'tasks_count': 5,
        'created_at': '2026-02-01T10:00:00.000000Z',
        'updated_at': null,
      });

      expect(department.id, 7);
      expect(department.name, 'Engineering');
      expect(department.description, 'Builds products.');
      expect(department.employeesCount, 3);
      expect(department.tasksCount, 5);
      expect(
        department.createdAt,
        DateTime.parse('2026-02-01T10:00:00.000000Z'),
      );
      expect(department.updatedAt, isNull);

      final noDescription = Department.fromJson({
        'id': 8,
        'name': 'Operations',
        'description': null,
      });
      expect(noDescription.description, isNull);
      expect(noDescription.employeesCount, 0);
      expect(noDescription.tasksCount, 0);
    },
  );

  test('department search matches names case-insensitively', () {
    const departments = [
      Department(id: 1, name: 'Engineering'),
      Department(id: 2, name: 'Finance'),
    ];

    expect(filterDepartments(departments, query: ' ENGINE '), [
      departments.first,
    ]);
  });

  group('LaravelDepartmentRepository', () {
    test('parses the wrapped department list and detail', () async {
      final api = _RecordingApiRequester()
        ..response = {
          'data': [
            {
              'id': 7,
              'name': 'Engineering',
              'description': 'Builds products.',
              'employees_count': 4,
              'tasks_count': 6,
            },
          ],
        };
      final repository = LaravelDepartmentRepository(api);

      final listed = (await repository.getDepartments()).single;
      expect(listed.name, 'Engineering');
      expect(listed.employeesCount, 4);
      expect(listed.tasksCount, 6);
      expect(api.path, ApiEndpoints.departments);
      expect(api.method, 'GET');

      api.response = {
        'data': {'id': 7, 'name': 'Engineering', 'description': null},
      };
      final detail = await repository.getDepartment(7);
      expect(detail.id, 7);
      expect(detail.description, isNull);
      expect(api.path, ApiEndpoints.department(7));
    });

    test('sends exact create and edit request payloads', () async {
      final api = _RecordingApiRequester()
        ..response = {
          'data': {'id': 7, 'name': 'Engineering', 'description': null},
        };
      final repository = LaravelDepartmentRepository(api);

      await repository.createDepartment(name: 'Engineering', description: null);
      expect(api.path, ApiEndpoints.departments);
      expect(api.method, 'POST');
      expect(api.data, {'name': 'Engineering', 'description': null});

      await repository.updateDepartment(
        id: 7,
        name: 'Product Engineering',
        description: 'Builds products.',
      );
      expect(api.path, ApiEndpoints.department(7));
      expect(api.method, 'PUT');
      expect(api.data, {
        'name': 'Product Engineering',
        'description': 'Builds products.',
      });
    });

    test('rejects malformed list and detail wrappers', () async {
      final api = _RecordingApiRequester()..response = {'departments': []};
      final repository = LaravelDepartmentRepository(api);
      await expectLater(repository.getDepartments(), throwsFormatException);

      api.response = {
        'department': {'id': 7},
      };
      await expectLater(repository.getDepartment(7), throwsFormatException);
    });
  });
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
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async =>
      _makeResponse('GET', path);

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) async {
    this.data = data;
    return _makeResponse('POST', path);
  }

  @override
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  }) async {
    this.data = data;
    return _makeResponse('POST', path);
  }

  @override
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  }) async => _makeResponse('GET', path);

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
