import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';

import 'reports_test_data.dart';

void main() {
  test('GETs reports with the backend query parameter names', () async {
    final api = _FakeApiRequester(getData: reportsResponse());
    final repository = LaravelReportsRepository(api);

    await repository.getReport(
      ReportsFilters(
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 30),
        departmentId: 4,
        employeeId: 9,
        status: TaskStatus.completed,
        priority: TaskPriority.high,
        interval: ReportInterval.week,
      ),
    );

    final uri = Uri.parse(api.lastGetPath!);
    expect(uri.path, 'reports');
    expect(uri.queryParameters, {
      'from': '2026-12-01',
      'to': '2026-12-30',
      'department_id': '4',
      'employee_id': '9',
      'status': 'completed',
      'priority': 'high',
      'interval': 'week',
    });
  });

  test(
    'uses the default day interval and parses the wrapped response',
    () async {
      final api = _FakeApiRequester(getData: reportsResponse());
      final repository = LaravelReportsRepository(api);

      final report = await repository.getReport(const ReportsFilters());

      expect(Uri.parse(api.lastGetPath!).queryParameters, {'interval': 'day'});
      expect(report.overview.completedTasks, 4);
    },
  );

  test('propagates API errors', () async {
    const error = ApiException('Unauthorized.', statusCode: 401);
    final repository = LaravelReportsRepository(
      _FakeApiRequester(getError: error),
    );

    await expectLater(
      repository.getReport(const ReportsFilters()),
      throwsA(same(error)),
    );
  });
}

class _FakeApiRequester implements ApiRequester {
  _FakeApiRequester({this.getData, this.getError});

  final Object? getData;
  final Object? getError;
  String? lastGetPath;

  @override
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    lastGetPath = path;
    if (getError != null) {
      throw getError!;
    }
    return Response<dynamic>(
      data: getData,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> delete(String path) => throw UnimplementedError();
}
