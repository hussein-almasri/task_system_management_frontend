import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';
import 'package:task_system_management_frontend/features/dashboard/models/dashboard_activity.dart';
import 'package:task_system_management_frontend/features/dashboard/state/admin_dashboard_controller.dart';

void main() {
  test('dashboard can retry after an API error', () async {
    final controller = AdminDashboardController(_RetryRepository());

    await controller.load();
    expect(controller.state.status, AdminDashboardStatus.error);

    await controller.load();
    expect(controller.state.status, AdminDashboardStatus.loaded);
    expect(controller.state.departmentCount, 3);
    controller.dispose();
  });

  test('dashboard identifies an expired session', () async {
    final controller = AdminDashboardController(
      _ErrorRepository(const ApiException('Unauthenticated.', statusCode: 401)),
    );

    await controller.load();

    expect(controller.state.status, AdminDashboardStatus.error);
    expect(controller.state.sessionExpired, isTrue);
    controller.dispose();
  });
}

class _RetryRepository implements AdminDashboardRepository {
  int _calls = 0;

  @override
  Future<int> fetchDepartmentCount() async {
    _calls++;
    if (_calls == 1) {
      throw const ApiException('Server error.', statusCode: 500);
    }
    return 3;
  }

  @override
  Future<List<DashboardActivity>> fetchRecentActivities() async => const [];
}

class _ErrorRepository implements AdminDashboardRepository {
  const _ErrorRepository(this.error);

  final ApiException error;

  @override
  Future<int> fetchDepartmentCount() => Future.error(error);

  @override
  Future<List<DashboardActivity>> fetchRecentActivities() => Future.error(error);
}
