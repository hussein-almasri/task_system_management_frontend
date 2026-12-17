import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';

import '../../tasks/data/task_management_repository.dart';
import '../../tasks/screens/task_list_screen.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../reports/data/reports_repository.dart';
import '../../reports/screens/reports_screen.dart';
import '../../users/data/user_management_repository.dart';
import '../models/auth_user.dart';

class RoleHomeScreen extends StatelessWidget {
  const RoleHomeScreen({
    super.key,
    required this.user,
    required this.notificationsRepository,
    required this.taskManagementRepository,
    required this.userManagementRepository,
    required this.reportsRepository,
    required this.onLogout,
  });

  final AuthUser user;
  final NotificationsRepository notificationsRepository;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final ReportsRepository reportsRepository;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final workspaceTitle = switch (user.role) {
      AppRole.admin => AppLocalizations.of(context).adminWorkspace,
      AppRole.departmentManager => AppLocalizations.of(context).managerWorkspace,
      AppRole.employee => AppLocalizations.of(context).myWorkspace,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)
              .fromEnglishSource('Task Management System'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: Color(0xFFE5EAF0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: AppTheme.navy,
                      size: 36,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      workspaceTitle,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context).signedInAs(user.name),
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),
                    _ProfileRow(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('Email'),
                      value: user.email,
                    ),
                    _ProfileRow(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('Role'),
                      value: AppLocalizations.of(context).appRole(user.role),
                    ),
                    _ProfileRow(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('Department'),
                      value: user.department?.name ?? AppLocalizations.of(context).notAssigned,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TaskListScreen(
                              user: user,
                              repository: taskManagementRepository,
                              userManagementRepository:
                                  userManagementRepository,
                              onLogout: onLogout,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.task_alt_outlined),
                      label: Text(
                        AppLocalizations.of(context)
                            .fromEnglishSource('Open tasks'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context).fromEnglishSource(
                        AppLocalizations.of(context).viewTasksAccount,
                      ),
                      style: TextStyle(color: AppTheme.mutedText, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReportsScreen(
                              user: user,
                              repository: reportsRepository,
                              userManagementRepository:
                                  userManagementRepository,
                              onLogout: onLogout,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.analytics_outlined),
                      label: Text(
                        AppLocalizations.of(context)
                            .fromEnglishSource('Reports & Analytics'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.mutedText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
