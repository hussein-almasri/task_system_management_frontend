import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../data/admin_dashboard_repository.dart';
import '../state/admin_dashboard_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/screens/notification_entry_button.dart';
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
        title: const Text('Task Management System'),
        actions: [
          NotificationEntryButton(
            repository: widget.notificationsRepository,
            user: widget.user,
            taskManagementRepository: widget.taskManagementRepository,
            userManagementRepository: widget.userManagementRepository,
            onLogout: widget.onLogout,
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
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
                          Text(
                            'System overview',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppTheme.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 14),
                          _MetricGrid(departmentCount: state.departmentCount),
                          if (state.status == AdminDashboardStatus.loading) ...[
                            const SizedBox(height: 16),
                            const _LoadingNotice(),
                          ],
                          if (state.status == AdminDashboardStatus.error) ...[
                            const SizedBox(height: 16),
                            _DashboardError(
                              message:
                                  state.errorMessage ??
                                  'Dashboard data could not be loaded.',
                              onRetry: _controller.load,
                            ),
                          ],
                          if (state.status == AdminDashboardStatus.loaded &&
                              state.departmentCount == 0) ...[
                            const SizedBox(height: 16),
                            const _EmptyDepartmentsNotice(),
                          ],
                          const SizedBox(height: 14),
                          const _DashboardAvailabilityNotice(),
                          const SizedBox(height: 28),
                          Text(
                            'Management',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppTheme.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 14),
                          _ComingSoonTile(
                            title: 'User Management',
                            description: 'Manage company accounts and access.',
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
                            title: 'Department Management',
                            description:
                                'Manage company departments and descriptions.',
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
                            title: 'Task Management',
                            description: 'Create and track work across teams.',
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
                            title: 'Reports & Analytics',
                            description:
                                'Review task trends and team statistics.',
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
        const Text(
          'Here is an overview of your organization.',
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
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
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
                    '${user.role.label} · ${user.department?.name ?? 'No department'}',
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
              child: const _MetricCard(
                title: 'Total users',
                value: '—',
                caption: 'Not available yet',
                icon: Icons.people_alt_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _MetricCard(
                title: 'Total departments',
                value: departmentCount?.toString() ?? '—',
                caption: 'Company departments',
                icon: Icons.apartment_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: const _MetricCard(
                title: 'Total tasks',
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
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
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
    return const Card(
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
            Expanded(child: Text('Loading department summary...', maxLines: 2)),
          ],
        ),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFEF3F2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: const TextStyle(color: Color(0xFF912018))),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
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
    return const Card(
      child: ListTile(
        leading: Icon(Icons.info_outline, color: AppTheme.navyLight),
        title: Text('No departments are configured yet.'),
        subtitle: Text(
          'The department total is based on the complete API collection.',
        ),
      ),
    );
  }
}

class _DashboardAvailabilityNotice extends StatelessWidget {
  const _DashboardAvailabilityNotice();

  @override
  Widget build(BuildContext context) {
    return const Card(
      color: Color(0xFFF0F4F8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppTheme.navyLight),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Some dashboard statistics are not available yet.',
                style: TextStyle(color: AppTheme.navy, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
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
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5EAF0)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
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
                  const Chip(
                    label: Text(
                      'Coming soon',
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
