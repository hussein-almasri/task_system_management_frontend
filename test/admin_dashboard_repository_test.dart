import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/dashboard/data/admin_dashboard_repository.dart';

void main() {
  test('counts the backend unpaginated department collection', () {
    final count = LaravelAdminDashboardRepository.parseDepartmentCount({
      'data': [
        {'id': 1, 'name': 'Operations'},
        {'id': 2, 'name': 'Finance'},
      ],
    });

    expect(count, 2);
  });

  test('uses paginator total instead of the current page length', () {
    final count = LaravelAdminDashboardRepository.parseDepartmentCount({
      'data': [
        {'id': 1, 'name': 'Operations'},
      ],
      'meta': {'total': 24},
    });

    expect(count, 24);
  });

  test('does not use a page length when pagination metadata lacks a total', () {
    expect(
      () => LaravelAdminDashboardRepository.parseDepartmentCount({
        'data': [
          {'id': 1, 'name': 'Operations'},
        ],
        'meta': {'current_page': 1},
      }),
      throwsFormatException,
    );
  });

  test('does not treat a linked page as the total collection', () {
    expect(
      () => LaravelAdminDashboardRepository.parseDepartmentCount({
        'data': [
          {'id': 1, 'name': 'Operations'},
        ],
        'links': {'next': '/api/departments?page=2'},
      }),
      throwsFormatException,
    );
  });
}
