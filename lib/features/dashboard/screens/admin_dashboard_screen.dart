import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../auth/models/auth_user.dart';
import '../data/admin_dashboard_repository.dart';
import '../models/dashboard_activity.dart';
import '../state/admin_dashboard_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/screens/user_list_screen.dart';
import '../../tasks/data/task_management_repository.dart';
import '../../tasks/screens/task_list_screen.dart';
import '../../departments/data/department_repository.dart';
import '../../departments/screens/department_list_screen.dart';
import '../../reports/data/reports_repository.dart';
import '../../reports/screens/reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.departmentRepository,
    required this.notificationsRepository,
    required this.taskManagementRepository,
    required this.userManagementRepository,
    required this.reportsRepository,
    required this.onLogout,
  });

  final AuthUser user;
  final AdminDashboardRepository repository;
  final DepartmentRepository departmentRepository;
  final NotificationsRepository notificationsRepository;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final ReportsRepository reportsRepository;
  final Future<void> Function() onLogout;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminDashboardController _controller;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AdminDashboardController(widget.repository)
      ..addListener(_handleDashboardState);
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleDashboardState)
      ..dispose();
    super.dispose();
  }

  void _handleDashboardState() {
    if (_controller.state.sessionExpired && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)
              .fromEnglishSource('Task Management System'),
        ),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final state = _controller.state;
            return RefreshIndicator(
              onRefresh: _controller.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _WelcomeHeader(name: widget.user.name),
                          const SizedBox(height: 20),
                          _AccountCard(user: widget.user),
                          const SizedBox(height: 28),
                          AppSectionHeader(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('System overview'),
                          ),
                          const SizedBox(height: 14),
                          _MetricGrid(departmentCount: state.departmentCount),
                          if (state.status == AdminDashboardStatus.loading) ...[
                            const SizedBox(height: 16),
                            const _LoadingNotice(),
                          ],
                          if (state.status == AdminDashboardStatus.error) ...[
                            const SizedBox(height: 16),
                            AppErrorState(
                              message:
                                  state.errorMessage ??
                                  'Dashboard data could not be loaded.',
                              onRetry: () => unawaited(_controller.load()),
                            ),
                          ],
                          if (state.status == AdminDashboardStatus.loaded &&
                              state.departmentCount == 0) ...[
                            const SizedBox(height: 16),
                            const _EmptyDepartmentsNotice(),
                          ],
                          const SizedBox(height: 14),
                          _RecentActivitiesSection(
                            activities: state.recentActivities,
                            onRetry: _controller.load,
                          ),
                          const SizedBox(height: 28),
                          AppSectionHeader(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('Management'),
                          ),
                          const SizedBox(height: 14),
                          _ComingSoonTile(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('User Management'),
                            description: AppLocalizations.of(context)
                                .fromEnglishSource(
                                  'Manage company accounts and access.',
                                ),
                            icon: Icons.people_outline,
                            comingSoon: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => UserListScreen(
                                    admin: widget.user,
                                    repository: widget.userManagementRepository,
                                    onLogout: widget.onLogout,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _ComingSoonTile(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('Department Management'),
                            description: AppLocalizations.of(context)
                                .fromEnglishSource(
                                  'Manage company departments and descriptions.',
                                ),
                            icon: Icons.apartment_outlined,
                            comingSoon: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DepartmentListScreen(
                                    user: widget.user,
                                    repository: widget.departmentRepository,
                                    onLogout: widget.onLogout,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _ComingSoonTile(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('Task Management'),
                            description: AppLocalizations.of(context)
                                .fromEnglishSource(
                                  'Create and track work across teams.',
                                ),
                            icon: Icons.task_alt_outlined,
                            comingSoon: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TaskListScreen(
                                    user: widget.user,
                                    repository: widget.taskManagementRepository,
                                    userManagementRepository:
                                        widget.userManagementRepository,
                                    onLogout: widget.onLogout,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _ComingSoonTile(
                            title: AppLocalizations.of(context)
                                .fromEnglishSource('Reports & Analytics'),
                            description: AppLocalizations.of(context)
                                .fromEnglishSource(
                                  'Review task trends and team statistics.',
                                ),
                            icon: Icons.analytics_outlined,
                            comingSoon: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ReportsScreen(
                                    user: widget.user,
                                    repository: widget.reportsRepository,
                                    departmentRepository:
                                        widget.departmentRepository,
                                    userManagementRepository:
                                        widget.userManagementRepository,
                                    onLogout: widget.onLogout,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, $name',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)
              .fromEnglishSource('Here is an overview of your organization.'),
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: AppTheme.navy,
              child: Text(
                _initials(user.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.email,
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppLocalizations.of(context).appRole(user.role)} · ${user.department?.name ?? AppLocalizations.of(context).noDepartmentOption}',
                    style: const TextStyle(
                      color: AppTheme.navyLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.account_circle_outlined,
              color: AppTheme.mutedText,
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.departmentCount});

  final int? departmentCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 3;
        const spacing = 10.0;
        final cardWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          alignment: WrapAlignment.spaceBetween,
          children: [
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                title: AppLocalizations.of(context)
                    .fromEnglishSource('Total users'),
                value: '—',
                caption: 'Not available yet',
                icon: Icons.people_alt_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                title: AppLocalizations.of(context)
                    .fromEnglishSource('Total departments'),
                value: departmentCount == null
                    ? '—'
                    : intl.NumberFormat.decimalPattern(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(departmentCount),
                caption: 'Company departments',
                icon: Icons.apartment_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                title: AppLocalizations.of(context)
                    .fromEnglishSource('Total tasks'),
                value: '—',
                caption: 'Not available yet',
                icon: Icons.task_alt_outlined,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.navyLight, size: 22),
            const SizedBox(height: 10),
            Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.navy,
                fontSize: 12,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mutedText,
                fontSize: 10,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingNotice extends StatelessWidget {
  const _LoadingNotice();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)
                    .fromEnglishSource('Loading department summary...'),
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDepartmentsNotice extends StatelessWidget {
  const _EmptyDepartmentsNotice();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.info_outline, color: AppTheme.navyLight),
        title: Text(
          AppLocalizations.of(context)
              .fromEnglishSource('No departments are configured yet.'),
        ),
        subtitle: Text(
          AppLocalizations.of(context).fromEnglishSource(
            'The department total is based on the complete API collection.',
          ),
        ),
      ),
    );
  }
}

class _RecentActivitiesSection extends StatelessWidget {
  const _RecentActivitiesSection({
    required this.activities,
    required this.onRetry,
  });

  final List<DashboardActivity> activities;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context).recentActivities,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(AppLocalizations.of(context).retryActivities),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (activities.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history, size: 48, color: AppTheme.mutedText),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context).recentActivitiesEmpty,
                        style: TextStyle(color: AppTheme.mutedText),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...activities.map((activity) => _ActivityItem(activity: activity)),
          ],
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.activity});

  final DashboardActivity activity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actionText = _localizeAction(activity.action, l10n);
    final userName = activity.user?.name ?? l10n.activityUnknown;
    final taskTitle = activity.task?.title;
    final timeText = activity.createdAt != null
        ? intl.DateFormat.yMMMd().add_jm()
            .format(activity.createdAt!.toLocal())
        : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _activityIcon(activity.action),
            size: 20,
            color: AppTheme.navyLight,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '$userName ${l10n.activityBy} ',
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: actionText,
                        style: const TextStyle(
                          color: AppTheme.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (taskTitle != null)
                        TextSpan(
                          text: ' ${l10n.activityOnTask} "$taskTitle"',
                          style: const TextStyle(
                            color: AppTheme.secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                if (timeText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    timeText,
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _activityIcon(String action) {
    return switch (action) {
      'created' => Icons.add_circle_outline,
      'updated' => Icons.edit,
      'status_changed' => Icons.sync,
      'due_date_changed' => Icons.schedule_outlined,
      'priority_changed' => Icons.flag_outlined,
      'deleted' => Icons.delete_outline,
      'restored' => Icons.restore_from_trash_outlined,
      _ => Icons.history,
    };
  }

  String _localizeAction(String action, AppLocalizations l10n) {
    return switch (action) {
      'created' => l10n.activityCreated,
      'updated' => l10n.activityUpdated,
      'status_changed' => l10n.activityStatusChanged,
      'due_date_changed' => l10n.activityDueDateChanged,
      'priority_changed' => l10n.activityPriorityChanged,
      'deleted' => l10n.activityDeleted,
      'restored' => l10n.activityRestored,
      'task_updated' => l10n.taskUpdatedAction,
      _ => l10n.activityUnknown,
    };
  }
}

class _ComingSoonTile extends StatelessWidget {
  const _ComingSoonTile({
    required this.title,
    required this.description,
    required this.icon,
    this.onTap,
    this.comingSoon = true,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onTap;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppTheme.navy, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (comingSoon)
                  Chip(
                    label: Text(
                      AppLocalizations.of(context)
                          .fromEnglishSource('Coming soon'),
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: Color(0xFFEAF0F7),
                    side: BorderSide(color: Color(0xFFD5DFEA)),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
