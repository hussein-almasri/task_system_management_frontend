import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/localization/locale_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/app_localization_config.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/app_navigation_shell.dart';
import '../features/auth/state/auth_controller.dart';
import '../features/dashboard/data/admin_dashboard_repository.dart';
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
    this.localeController,
  });

  final AuthController authController;
  final AdminDashboardRepository adminDashboardRepository;
  final DepartmentRepository departmentRepository;
  final NotificationsRepository notificationsRepository;
  final ReportsRepository reportsRepository;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final LocaleController? localeController;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final LocaleController _localeController;

  @override
  void initState() {
    super.initState();
    _localeController =
        widget.localeController ??
        LocaleController(preferenceStore: MemoryLocalePreferenceStore());
    unawaited(_localeController.restore());
    unawaited(widget.authController.restoreSession());
  }

  @override
  void dispose() {
    widget.authController.dispose();
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _localeController,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        locale: _localeController.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizationConfig.delegates,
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
                return AppNavigationShell(
                  user: user,
                  adminDashboardRepository: widget.adminDashboardRepository,
                  departmentRepository: widget.departmentRepository,
                  notificationsRepository: widget.notificationsRepository,
                  taskManagementRepository: widget.taskManagementRepository,
                  userManagementRepository: widget.userManagementRepository,
                  reportsRepository: widget.reportsRepository,
                  localeController: _localeController,
                  onLogout: widget.authController.logout,
                );
            }
          },
        ),
      ),
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context).sessionLoading),
          ],
        ),
      ),
    );
  }
}
