import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

void main() {
  group('ManagedUser', () {
    test('parses backend user fields and nested role and department', () {
      final user = ManagedUser.fromJson(_userJson());

      expect(user.id, 13);
      expect(user.name, 'Jordan Employee');
      expect(user.roleLabel, 'Employee');
      expect(user.departmentName, 'Operations');
      expect(user.status, UserStatus.active);
      expect(user.createdAt, DateTime.parse('2025-03-10T09:30:00.000000Z'));
    });

    test('accepts an administrator with a null department relationship', () {
      final user = ManagedUser.fromJson(
        _userJson(
          roleId: 1,
          roleName: 'admin',
          departmentId: null,
          departmentName: null,
        ),
      );

      expect(user.roleName, 'admin');
      expect(user.departmentId, isNull);
      expect(user.departmentName, isNull);
    });

    test('parses legacy users with blank or missing name and email', () {
      final blankFields = ManagedUser.fromJson(
        _userJson(id: 10, name: ' \t ', email: '  '),
      );
      final missingFieldsJson = _userJson(id: 11)
        ..remove('name')
        ..remove('email');
      final missingFields = ManagedUser.fromJson(missingFieldsJson);
      final nullFields = ManagedUser.fromJson(
        _userJson(id: 12)
          ..['name'] = null
          ..['email'] = null,
      );

      expect(blankFields.id, 10);
      expect(blankFields.name, isEmpty);
      expect(blankFields.email, isEmpty);
      expect(blankFields.displayName, 'Unnamed user');
      expect(blankFields.displayEmail, 'No email provided');
      expect(missingFields.id, 11);
      expect(missingFields.displayName, 'Unnamed user');
      expect(missingFields.displayEmail, 'No email provided');
      expect(nullFields.id, 12);
      expect(nullFields.displayName, 'Unnamed user');
      expect(nullFields.displayEmail, 'No email provided');
    });

    test('trims valid user names and emails', () {
      final user = ManagedUser.fromJson(
        _userJson(name: '  Jordan Employee \t', email: ' jordan@example.com '),
      );

      expect(user.name, 'Jordan Employee');
      expect(user.email, 'jordan@example.com');
      expect(user.displayName, 'Jordan Employee');
      expect(user.displayEmail, 'jordan@example.com');
    });

    test('rejects invalid IDs and malformed user, role, or status fields', () {
      final invalidId = _userJson()..['id'] = '13';
      final invalidName = _userJson()..['name'] = 13;
      final invalidEmail = _userJson()..['email'] = false;
      final invalidRole = _userJson()..['role'] = {'id': 3, 'name': 13};
      final invalidStatus = _userJson()..['status'] = 'paused';

      for (final json in [
        invalidId,
        invalidName,
        invalidEmail,
        invalidRole,
        invalidStatus,
      ]) {
        expect(
          () => ManagedUser.fromJson(json),
          throwsA(isA<FormatException>()),
        );
      }
    });

    test('rejects unknown status instead of guessing', () {
      final json = _userJson()..['status'] = 'paused';
      expect(() => ManagedUser.fromJson(json), throwsA(isA<FormatException>()));
    });

    test('searches by name/email and applies role, department, and status', () {
      final matching = ManagedUser.fromJson(_userJson());
      final inactive = ManagedUser.fromJson(
        _userJson(
          id: 14,
          name: 'Taylor Manager',
          email: 'taylor@example.com',
          roleId: 2,
          roleName: 'department_manager',
          status: 'inactive',
        ),
      );

      expect(filterManagedUsers([matching, inactive], query: 'JORDAN'), [
        matching,
      ]);
      expect(
        filterManagedUsers(
          [matching, inactive],
          roleId: 3,
          departmentId: 7,
          status: UserStatus.active,
        ),
        [matching],
      );
      expect(
        filterManagedUsers([matching, inactive], query: 'missing'),
        isEmpty,
      );
    });
  });

  group('LaravelUserManagementRepository', () {
    test(
      'parses the Laravel role and department resource collections',
      () async {
        final api = _RecordingApiRequester()
          ..response = {
            'data': [
              {'id': 1, 'name': 'admin', 'description': null},
            ],
          };
        final repository = LaravelUserManagementRepository(api);

        expect((await repository.getRoles()).single.name, 'admin');
        expect(api.path, ApiEndpoints.roles);

        api.response = {
          'data': [
            {
              'id': 7,
              'name': 'Operations',
              'description': 'Company operations',
              'created_at': '2025-03-10T09:30:00.000000Z',
              'updated_at': '2025-03-11T09:30:00.000000Z',
            },
          ],
        };
        expect((await repository.getDepartments()).single.name, 'Operations');
        expect(api.path, ApiEndpoints.departments);
      },
    );

    test('parses wrapped user collections and sends create payload', () async {
      final api = _RecordingApiRequester()
        ..response = {
          'data': [_userJson()],
        };
      final repository = LaravelUserManagementRepository(api);

      final users = await repository.getUsers();
      expect(api.path, ApiEndpoints.users);
      expect(users.single.id, 13);

      api.response = {'data': _userJson()};
      await repository.createUser(
        name: 'Jordan Employee',
        email: 'jordan@example.com',
        password: 'secure-pass-123',
        roleId: 3,
        departmentId: 7,
      );
      expect(api.path, ApiEndpoints.users);
      expect(api.method, 'POST');
      expect(api.data, {
        'name': 'Jordan Employee',
        'email': 'jordan@example.com',
        'password': 'secure-pass-123',
        'role_id': 3,
        'department_id': 7,
      });
      final createPayload = api.data as Map<String, Object?>;
      expect(createPayload.containsKey('password_confirmation'), isFalse);
    });

    test('omits blank edit password and patches account status', () async {
      final api = _RecordingApiRequester()..response = {'data': _userJson()};
      final repository = LaravelUserManagementRepository(api);

      await repository.updateUser(
        id: 13,
        name: 'Jordan Employee',
        email: 'jordan@example.com',
        roleId: 3,
        departmentId: 7,
      );
      expect(api.method, 'PUT');
      expect(api.path, ApiEndpoints.user(13));
      final updatePayload = api.data as Map<String, Object?>;
      expect(updatePayload.containsKey('password'), isFalse);

      await repository.updateStatus(13, UserStatus.inactive);
      expect(api.method, 'PATCH');
      expect(api.path, ApiEndpoints.userStatus(13));
      expect(api.data, {'status': 'inactive'});
    });

    test('rejects malformed collection response', () async {
      final api = _RecordingApiRequester()..response = {'users': []};
      final repository = LaravelUserManagementRepository(api);

      await expectLater(repository.getUsers(), throwsFormatException);
    });
  });
}

Map<String, dynamic> _userJson({
  int id = 13,
  String name = 'Jordan Employee',
  String email = 'jordan@example.com',
  int roleId = 3,
  String roleName = 'employee',
  String status = 'active',
  int? departmentId = 7,
  String? departmentName = 'Operations',
}) {
  return {
    'id': id,
    'name': name,
    'email': email,
    'status': status,
    'role_id': roleId,
    'department_id': departmentId,
    'role': {'id': roleId, 'name': roleName},
    'department': departmentId == null
        ? null
        : {'id': departmentId, 'name': departmentName},
    'created_at': '2025-03-10T09:30:00.000000Z',
    'updated_at': '2025-03-11T09:30:00.000000Z',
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
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    return _makeResponse('GET', path);
  }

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
  Future<Response<dynamic>> delete(String path) async {
    return _makeResponse('DELETE', path);
  }
}
