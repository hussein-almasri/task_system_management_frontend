import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/screens/app_navigation_shell.dart';

void main() {
  group('role navigation destinations', () {
    test('admin has overview, tasks, reports, notifications, and more', () {
      final destinations = destinationsForRole(AppRole.admin);
      expect(destinations.map((item) => item.label), [
        'Overview',
        'Tasks',
        'Reports',
        'Notifications',
        'More',
      ]);
    });

    test('manager has no management destination', () {
      final destinations = destinationsForRole(AppRole.departmentManager);
      expect(destinations.map((item) => item.label), [
        'Overview',
        'Tasks',
        'Reports',
        'Notifications',
        'Profile',
      ]);
      expect(
        destinations.any((item) => item.id == RoleDestination.more),
        isFalse,
      );
    });

    test('employee has personal tasks and no management destination', () {
      final destinations = destinationsForRole(AppRole.employee);
      expect(destinations.map((item) => item.label), [
        'Overview',
        'My Tasks',
        'Reports',
        'Notifications',
        'Profile',
      ]);
      expect(
        destinations.any((item) => item.id == RoleDestination.overview),
        isTrue,
      );
      expect(
        destinations.any((item) => item.id == RoleDestination.more),
        isFalse,
      );
    });
  });
}
