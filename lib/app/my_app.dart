import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/models/auth_user.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/role_home_screen.dart';
import '../features/auth/state/auth_controller.dart';
import '../features/dashboard/data/admin_dashboard_repository.dart';
import '../features/dashboard/screens/admin_dashboard_screen.dart';
import '../features/departments/data/department_repository.dart';
import '../features/notifications/data/notifications_repository.dart';
import '../features/reports/data/reports_repository.dart';
import '../features/tasks/data/task_management_repository.dart';
import '../features/users/data/user_management_repository.dart';

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.authController,
    required this.adminDashboardRepository,
    required this.departmentRepository,
    required this.notificationsRepository,
    required this.reportsRepository,
    required this.taskManagementRepository,
    required this.userManagementRepository,
  });

  final AuthController authController;
  final AdminDashboardRepository adminDashboardRepository;
  final DepartmentRepository departmentRepository;
  final NotificationsRepository notificationsRepository;
  final ReportsRepository reportsRepository;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.authController.restoreSession());
  }

  @override
  void dispose() {
    widget.authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedBuilder(
        animation: widget.authController,
        builder: (context, _) {
          final state = widget.authController.state;
          switch (state.status) {
            case AuthStatus.loading:
              return const _SessionLoadingScreen();
            case AuthStatus.unauthenticated:
              return LoginScreen(controller: widget.authController);
            case AuthStatus.authenticated:
              final user = state.user!;
              if (user.role == AppRole.admin) {
                return AdminDashboardScreen(
                  user: user,
                  repository: widget.adminDashboardRepository,
                  departmentRepository: widget.departmentRepository,
                  notificationsRepository: widget.notificationsRepository,
                  taskManagementRepository: widget.taskManagementRepository,
                  userManagementRepository: widget.userManagementRepository,
                  reportsRepository: widget.reportsRepository,
                  onLogout: widget.authController.logout,
                );
              }
              return RoleHomeScreen(
                user: user,
                notificationsRepository: widget.notificationsRepository,
                taskManagementRepository: widget.taskManagementRepository,
                userManagementRepository: widget.userManagementRepository,
                reportsRepository: widget.reportsRepository,
                onLogout: widget.authController.logout,
              );
          }
        },
      ),
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
