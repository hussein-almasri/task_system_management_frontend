import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/auth/screens/app_navigation_shell.dart';

void main() {
  group('role navigation destinations', () {
    test('admin has overview, tasks, trash, reports, notifications, more, and archives', () {
      final destinations = destinationsForRole(AppRole.admin);
      expect(destinations.map((item) => item.label), [
        'Overview',
        'Tasks',
        'Trash',
        'Reports',
        'Notifications',
        'More',
        'Archives',
      ]);
    });

    test('manager has overview, tasks, trash, reports, notifications, profile, and archives', () {
      final destinations = destinationsForRole(AppRole.departmentManager);
      expect(destinations.map((item) => item.label), [
        'Overview',
        'Tasks',
        'Trash',
        'Reports',
        'Notifications',
        'Profile',
        'Archives',
      ]);
      expect(
        destinations.any((item) => item.id == RoleDestination.more),
        isFalse,
      );
      expect(
        destinations.any((item) => item.id == RoleDestination.trash),
        isTrue,
      );
      expect(
        destinations.any((item) => item.id == RoleDestination.archives),
        isTrue,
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
