import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app/my_app.dart';
import 'core/network/api_client.dart';
import 'core/localization/locale_controller.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/auth_api.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/dashboard/data/admin_dashboard_repository.dart';
import 'features/departments/data/department_repository.dart';
import 'features/notifications/data/notifications_repository.dart';
import 'features/reports/data/reports_repository.dart';
import 'features/tasks/data/task_management_repository.dart';
import 'features/users/data/user_management_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const secureStorage = FlutterSecureStorage();
  final tokenStorage = TokenStorage(secureStorage);
  final apiClient = ApiClient(tokenStorage: tokenStorage);
  final authRepository = LaravelAuthRepository(
    AuthApi(apiClient),
    tokenStorage,
  );
  final dashboardRepository = LaravelAdminDashboardRepository(apiClient);
  final departmentRepository = LaravelDepartmentRepository(apiClient);
  final notificationsRepository = LaravelNotificationsRepository(apiClient);
  final reportsRepository = LaravelReportsRepository(apiClient);
  final taskManagementRepository = LaravelTaskManagementRepository(apiClient);
  final userManagementRepository = LaravelUserManagementRepository(apiClient);

  runApp(
    MyApp(
      authController: AuthController(authRepository),
      localeController: LocaleController(
        preferenceStore: SecureLocalePreferenceStore(secureStorage),
      ),
      adminDashboardRepository: dashboardRepository,
      departmentRepository: departmentRepository,
      notificationsRepository: notificationsRepository,
      reportsRepository: reportsRepository,
      taskManagementRepository: taskManagementRepository,
      userManagementRepository: userManagementRepository,
    ),
  );
}
