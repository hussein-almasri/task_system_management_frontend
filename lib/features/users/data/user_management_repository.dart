import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/managed_user.dart';

abstract interface class UserManagementRepository {
  Future<List<ManagedUser>> getUsers();
  Future<ManagedUser> getUser(int id);
  Future<List<UserRoleOption>> getRoles();
  Future<List<UserDepartmentOption>> getDepartments();
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  });
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  });
  Future<ManagedUser> updateStatus(int id, UserStatus status);
}

class LaravelUserManagementRepository implements UserManagementRepository {
  LaravelUserManagementRepository(this._api);

  final ApiRequester _api;

  @override
  Future<List<ManagedUser>> getUsers() async {
    final response = await _api.get(ApiEndpoints.users);
    return _readDiagnosticCollection(response, ManagedUser.fromJson, 'users');
  }

  @override
  Future<ManagedUser> getUser(int id) async {
    final response = await _api.get(ApiEndpoints.user(id));
    return ManagedUser.fromJson(_readResource(response.data, 'user'));
  }

  @override
  Future<List<UserRoleOption>> getRoles() async {
    final response = await _api.get(ApiEndpoints.roles);
    return _readDiagnosticCollection(
      response,
      UserRoleOption.fromJson,
      'roles',
    );
  }

  @override
  Future<List<UserDepartmentOption>> getDepartments() async {
    final response = await _api.get(ApiEndpoints.departments);
    return _readDiagnosticCollection(
      response,
      UserDepartmentOption.fromJson,
      'departments',
    );
  }

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) async {
    final response = await _api.post(
      ApiEndpoints.users,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'role_id': roleId,
        'department_id': departmentId,
      },
    );
    return ManagedUser.fromJson(_readResource(response.data, 'user'));
  }

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) async {
    final data = <String, Object?>{
      'name': name,
      'email': email,
      'role_id': roleId,
      'department_id': departmentId,
    };
    if (password != null && password.isNotEmpty) {
      data['password'] = password;
    }

    final response = await _api.put(ApiEndpoints.user(id), data: data);
    return ManagedUser.fromJson(_readResource(response.data, 'user'));
  }

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) async {
    final response = await _api.patch(
      ApiEndpoints.userStatus(id),
      data: {'status': status.apiValue},
    );
    return ManagedUser.fromJson(_readResource(response.data, 'user'));
  }

  static List<T> _readCollection<T>(
    Object? response,
    T Function(Map<String, dynamic>) parse,
    String resourceName,
  ) {
    if (response is! Map || response['data'] is! List) {
      throw FormatException(
        'The $resourceName response has an invalid format.',
      );
    }
    return (response['data'] as List)
        .map((item) {
          if (item is! Map) {
            throw FormatException(
              'The $resourceName response contains an invalid item.',
            );
          }
          return parse(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }

  static List<T> _readDiagnosticCollection<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic>) parse,
    String resourceName,
  ) {
    try {
      return _readCollection(response.data, parse, resourceName);
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[UserManagementDiagnostics] Parsing failed '
          'GET /api/$resourceName status=${response.statusCode ?? '<none>'} '
          'originalExceptionType=${error.runtimeType} '
          'originalExceptionMessage=$error',
        );
      }
      rethrow;
    }
  }

  static Map<String, dynamic> _readResource(
    Object? response,
    String resourceName,
  ) {
    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data'] as Map);
    }
    throw FormatException('The $resourceName response has an invalid format.');
  }
}
