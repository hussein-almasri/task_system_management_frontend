import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/department.dart';

abstract interface class DepartmentRepository {
  Future<List<Department>> getDepartments();
  Future<Department> getDepartment(int id);
  Future<Department> createDepartment({
    required String name,
    required String? description,
  });
  Future<Department> updateDepartment({
    required int id,
    required String name,
    required String? description,
  });
  Future<void> deleteDepartment({required int id});
}

class LaravelDepartmentRepository implements DepartmentRepository {
  LaravelDepartmentRepository(this._api);

  final ApiRequester _api;

  @override
  Future<List<Department>> getDepartments() async {
    final response = await _api.get(ApiEndpoints.departments);
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const FormatException(
        'The departments response has an invalid format.',
      );
    }
    return (body['data'] as List)
        .map((item) => Department.fromJson(_readObject(item)))
        .toList(growable: false);
  }

  @override
  Future<Department> getDepartment(int id) async {
    final response = await _api.get(ApiEndpoints.department(id));
    return Department.fromJson(_readResource(response.data));
  }

  @override
  Future<Department> createDepartment({
    required String name,
    required String? description,
  }) async {
    final response = await _api.post(
      ApiEndpoints.departments,
      data: {'name': name, 'description': description},
    );
    return Department.fromJson(_readResource(response.data));
  }

  @override
  Future<Department> updateDepartment({
    required int id,
    required String name,
    required String? description,
  }) async {
    final response = await _api.put(
      ApiEndpoints.department(id),
      data: {'name': name, 'description': description},
    );
    return Department.fromJson(_readResource(response.data));
  }

  @override
  Future<void> deleteDepartment({required int id}) async {
    await _api.delete(ApiEndpoints.department(id));
  }

  static Map<String, dynamic> _readResource(Object? response) {
    if (response is Map && response['data'] is Map) {
      return _readObject(response['data']);
    }
    throw const FormatException(
      'The department response has an invalid format.',
    );
  }

  static Map<String, dynamic> _readObject(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw const FormatException(
      'The departments response contains an invalid item.',
    );
  }
}
