import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../auth/models/auth_user.dart';
import '../../departments/data/department_repository.dart';
import '../../departments/screens/department_list_screen.dart';
import '../../reports/data/reports_repository.dart';
import '../../reports/models/reports_filters.dart';
import '../../reports/models/reports_report.dart';
import '../../reports/state/reports_controller.dart';
import '../../tasks/data/task_management_repository.dart';
import '../../tasks/models/task.dart';
import '../../tasks/screens/task_details_screen.dart';
import '../../tasks/screens/task_form_screen.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/screens/user_list_screen.dart';

class RoleDashboardScreen extends StatefulWidget {
  const RoleDashboardScreen({
    super.key,
    required this.user,
    required this.reportsRepository,
    required this.taskRepository,
    required this.userRepository,
    required this.departmentRepository,
    required this.onLogout,
    required this.onViewTasks,
    required this.onViewReports,
  });

  final AuthUser user;
  final ReportsRepository reportsRepository;
  final TaskManagementRepository taskRepository;
  final UserManagementRepository userRepository;
  final DepartmentRepository departmentRepository;
  final Future<void> Function() onLogout;
  final VoidCallback onViewTasks;
  final VoidCallback onViewReports;

  @override
  State<RoleDashboardScreen> createState() => _RoleDashboardScreenState();
}

class _RoleDashboardScreenState extends State<RoleDashboardScreen> {
  late final ReportsController _reportsController;
  List<ManagedTask> _tasks = const [];
  bool _tasksLoading = false;
  String? _tasksError;
  bool _logoutForExpiredSessionStarted = false;

  bool get _isEmployee => widget.user.role == AppRole.employee;

  @override
  void initState() {
    super.initState();
    _reportsController = ReportsController(
      widget.reportsRepository,
      initialFilters: ReportsFilters.forUser(widget.user),
    )..addListener(_handleReportState);
    unawaited(_reportsController.load());
    if (_isEmployee) unawaited(_loadTasks());
  }

  @override
  void dispose() {
    _reportsController
      ..removeListener(_handleReportState)
      ..dispose();
    super.dispose();
  }

  void _handleReportState() {
    if (_reportsController.state.sessionExpired &&
        !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _loadTasks() async {
    if (mounted) {
      setState(() {
        _tasksLoading = true;
        _tasksError = null;
      });
    }
    try {
      final tasks = (await widget.taskRepository.getTasks()).toList();
      tasks.sort(_compareDashboardTasks);
      if (mounted) setState(() => _tasks = tasks);
    } on ApiException catch (error) {
      if (error.statusCode == 401 && !_logoutForExpiredSessionStarted) {
        _logoutForExpiredSessionStarted = true;
        unawaited(widget.onLogout());
      }
      if (mounted) setState(() => _tasksError = error.message);
    } on AppException catch (error) {
      if (mounted) setState(() => _tasksError = error.message);
    } on FormatException catch (error) {
      if (mounted) setState(() => _tasksError = error.message);
    } finally {
      if (mounted) setState(() => _tasksLoading = false);
    }
  }

  Future<void> _refresh() async {
    await Future.wait([
      _reportsController.load(),
      if (_isEmployee) _loadTasks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _reportsController,
      builder: (context, _) {
        final state = _reportsController.state;
        return Scaffold(
          appBar: AppBar(title: const Text('Overview')),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DashboardHeader(user: widget.user),
                          const SizedBox(height: 24),
                          if (state.isRefreshing)
                            const LinearProgressIndicator(),
                          if (state.status == ReportsStatus.loading &&
                              state.report == null)
                            const SizedBox(
                              height: 260,
                              child: AppLoadingState(
                                message: 'Loading your overview…',
                              ),
                            )
                          else if (state.report == null)
                            AppErrorState(
                              message:
                                  state.errorMessage ??
                                  'Dashboard data could not be loaded.',
                              onRetry: () =>
                                  unawaited(_reportsController.load()),
                            )
                          else ...[
                            if (state.errorMessage != null) ...[
                              AppErrorState(
                                message: state.errorMessage!,
                                onRetry: () =>
                                    unawaited(_reportsController.load()),
                              ),
                              const SizedBox(height: 16),
                            ],
                            _buildKpis(context, state.report!),
                            const SizedBox(height: 26),
                            _buildRoleSections(context, state.report!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildKpis(BuildContext context, ReportsReport report) {
    final overview = report.overview;
    final items = switch (widget.user.role) {
      AppRole.admin => [
        _KpiData(
          'Total tasks',
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          'Completed',
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          'Pending',
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          'In progress',
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          'Overdue',
          overview.overdueTasks,
          Icons.warning_amber_outlined,
          AppTheme.error,
        ),
      ],
      AppRole.departmentManager => [
        _KpiData(
          'Department tasks',
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          'Completed',
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          'Pending',
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          'In progress',
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          'Overdue',
          overview.overdueTasks,
          Icons.warning_amber_outlined,
          AppTheme.error,
        ),
      ],
      AppRole.employee => [
        _KpiData(
          'Assigned tasks',
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          'Pending',
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          'In progress',
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          'Completed',
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          'Overdue',
          overview.overdueTasks,
          Icons.warning_amber_outlined,
          AppTheme.error,
        ),
      ],
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 960
            ? 5
            : constraints.maxWidth >= 600
            ? 3
            : constraints.maxWidth < 340
            ? 1
            : 2;
        final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _KpiCard(item: item),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRoleSections(BuildContext context, ReportsReport report) =>
      switch (widget.user.role) {
        AppRole.admin => _buildAdminSections(context, report),
        AppRole.departmentManager => _buildManagerSections(context, report),
        AppRole.employee => _buildEmployeeSections(context, report),
      };

  Widget _buildAdminSections(BuildContext context, ReportsReport report) {
    final sections = <Widget>[
      _DistributionSection(
        title: 'Task status',
        total: report.overview.totalTasks,
        rows: [
          for (final status in TaskStatus.values)
            _DistributionData(
              status.label,
              _statusCount(report, status),
              _statusColor(status),
            ),
        ],
      ),
      const SizedBox(height: 18),
      _DistributionSection(
        title: 'Priority overview',
        total: report.overview.totalTasks,
        rows: [
          for (final priority in TaskPriority.values)
            _DistributionData(
              priority.label,
              _priorityCount(report, priority),
              _priorityColor(priority),
            ),
        ],
      ),
      const SizedBox(height: 26),
      const AppSectionHeader(
        title: 'Departments',
        subtitle: 'Task totals and completion across the company',
      ),
      const SizedBox(height: 12),
      _DepartmentOverview(items: report.departmentStatistics ?? const []),
      const SizedBox(height: 26),
      const AppSectionHeader(title: 'Quick actions'),
      const SizedBox(height: 12),
      _QuickActions(
        actions: [
          _QuickAction('Create task', Icons.add_task, _createTask),
          _QuickAction('Manage users', Icons.people_outline, _manageUsers),
          _QuickAction(
            'Manage departments',
            Icons.apartment_outlined,
            _manageDepartments,
          ),
          _QuickAction(
            'View reports',
            Icons.analytics_outlined,
            widget.onViewReports,
          ),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections,
    );
  }

  Widget _buildManagerSections(BuildContext context, ReportsReport report) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DistributionSection(
            title: 'Department task status',
            total: report.overview.totalTasks,
            rows: [
              for (final status in TaskStatus.values)
                _DistributionData(
                  status.label,
                  _statusCount(report, status),
                  _statusColor(status),
                ),
            ],
          ),
          const SizedBox(height: 18),
          _DistributionSection(
            title: 'Department task priority',
            total: report.overview.totalTasks,
            rows: [
              for (final priority in TaskPriority.values)
                _DistributionData(
                  priority.label,
                  _priorityCount(report, priority),
                  _priorityColor(priority),
                ),
            ],
          ),
          const SizedBox(height: 26),
          const AppSectionHeader(
            title: 'Team assignments',
            subtitle: 'Current assigned tasks and responsible counts. These are assignment totals, not productivity measures.',
          ),
          const SizedBox(height: 12),
          _TeamAssignments(items: report.employeeStatistics),
          const SizedBox(height: 26),
          const AppSectionHeader(title: 'Quick actions'),
          const SizedBox(height: 12),
          _QuickActions(
            actions: [
              _QuickAction('Create task', Icons.add_task, _createTask),
              _QuickAction(
                'Department tasks',
                Icons.task_alt_outlined,
                widget.onViewTasks,
              ),
              _QuickAction(
                'View reports',
                Icons.analytics_outlined,
                widget.onViewReports,
              ),
            ],
          ),
        ],
      );

  Widget _buildEmployeeSections(BuildContext context, ReportsReport report) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(
            title: 'My tasks',
            subtitle: 'A quick look at tasks assigned to you',
          ),
          const SizedBox(height: 12),
          _EmployeeTaskPreview(
            tasks: _tasks,
            isLoading: _tasksLoading,
            errorMessage: _tasksError,
            onRetry: _loadTasks,
            onTaskTap: _openTask,
            onViewAll: widget.onViewTasks,
          ),
          const SizedBox(height: 26),
          _QuickActions(
            actions: [
              _QuickAction(
                'Open my tasks',
                Icons.task_alt_outlined,
                widget.onViewTasks,
              ),
              _QuickAction(
                'View reports',
                Icons.analytics_outlined,
                widget.onViewReports,
              ),
            ],
          ),
        ],
      );

  int _statusCount(ReportsReport report, TaskStatus status) {
    final row = report.statusDistribution.where(
      (item) => item.status == status,
    );
    if (row.isNotEmpty) return row.first.count;
    return switch (status) {
      TaskStatus.pending => report.overview.pendingTasks,
      TaskStatus.inProgress => report.overview.inProgressTasks,
      TaskStatus.onHold => report.overview.onHoldTasks,
      TaskStatus.completed => report.overview.completedTasks,
      TaskStatus.cancelled => report.overview.cancelledTasks,
    };
  }

  int _priorityCount(ReportsReport report, TaskPriority priority) {
    final row = report.priorityDistribution.where(
      (item) => item.priority == priority,
    );
    return row.isEmpty ? 0 : row.first.count;
  }

  Color _statusColor(TaskStatus status) => switch (status) {
    TaskStatus.pending => AppTheme.statusPending,
    TaskStatus.inProgress => AppTheme.statusInProgress,
    TaskStatus.onHold => AppTheme.statusOnHold,
    TaskStatus.completed => AppTheme.statusCompleted,
    TaskStatus.cancelled => AppTheme.statusCancelled,
  };

  Color _priorityColor(TaskPriority priority) => switch (priority) {
    TaskPriority.low => AppTheme.priorityLow,
    TaskPriority.medium => AppTheme.priorityMedium,
    TaskPriority.high => AppTheme.priorityHigh,
    TaskPriority.urgent => AppTheme.priorityUrgent,
  };

  Future<void> _createTask() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          user: widget.user,
          repository: widget.taskRepository,
          userManagementRepository: widget.userRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (created == true && mounted) await _refresh();
  }

  void _manageUsers() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => UserListScreen(
        admin: widget.user,
        repository: widget.userRepository,
        onLogout: widget.onLogout,
      ),
    ),
  );

  void _manageDepartments() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => DepartmentListScreen(
        user: widget.user,
        repository: widget.departmentRepository,
        onLogout: widget.onLogout,
      ),
    ),
  );

  Future<void> _openTask(ManagedTask task) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailsScreen(
          taskId: task.id,
          user: widget.user,
          repository: widget.taskRepository,
          userManagementRepository: widget.userRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (mounted) await _loadTasks();
  }

  int _compareDashboardTasks(ManagedTask first, ManagedTask second) {
    final firstOverdue = _isOverdue(first);
    final secondOverdue = _isOverdue(second);
    if (firstOverdue != secondOverdue) return firstOverdue ? -1 : 1;
    const priorityOrder = {
      TaskPriority.urgent: 0,
      TaskPriority.high: 1,
      TaskPriority.medium: 2,
      TaskPriority.low: 3,
    };
    final priorityComparison = priorityOrder[first.priority]!.compareTo(
      priorityOrder[second.priority]!,
    );
    if (priorityComparison != 0) return priorityComparison;
    final firstDue = first.dueDate;
    final secondDue = second.dueDate;
    if (firstDue == null) return secondDue == null ? 0 : 1;
    if (secondDue == null) return -1;
    return firstDue.compareTo(secondDue);
  }
}

bool _isOverdue(ManagedTask task) {
  if (task.dueDate == null ||
      task.status == TaskStatus.completed ||
      task.status == TaskStatus.cancelled) {
    return false;
  }
  final now = DateTime.now();
  final due = task.dueDate!.toLocal();
  return DateTime(
    due.year,
    due.month,
    due.day,
  ).isBefore(DateTime(now.year, now.month, now.day));
}

String? _taskDueLabel(BuildContext context, ManagedTask task) {
  final date = task.dueDate;
  if (date == null) return null;
  final local = date.toLocal();
  final today = DateTime.now();
  final dueDay = DateTime(local.year, local.month, local.day);
  final todayDate = DateTime(today.year, today.month, today.day);
  final difference = dueDay.difference(todayDate).inDays;
  final dateLabel = MaterialLocalizations.of(context).formatMediumDate(local);
  if (_isOverdue(task)) return 'Overdue · $dateLabel';
  if (difference == 0) return 'Due today · $dateLabel';
  if (difference == 1) return 'Due tomorrow · $dateLabel';
  if (difference <= 7) return 'Due in $difference days · $dateLabel';
  return 'Due $dateLabel';
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (user.role) {
      AppRole.admin => 'Administrator · Company-wide overview',
      AppRole.departmentManager =>
        '${user.role.label} · ${user.department?.name ?? 'Department not assigned'}',
      AppRole.employee =>
        '${user.role.label}${user.department == null ? '' : ' · ${user.department!.name}'}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome, ${user.name}',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.secondaryText),
        ),
      ],
    );
  }
}

class _KpiData {
  const _KpiData(this.label, this.value, this.icon, this.color);
  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.item});
  final _KpiData item;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: item.color, size: 21),
          const SizedBox(height: 12),
          Text(
            '${item.value}',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(item.label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}

class _DistributionData {
  const _DistributionData(this.label, this.count, this.color);
  final String label;
  final int count;
  final Color color;
}

class _DistributionSection extends StatelessWidget {
  const _DistributionSection({
    required this.title,
    required this.total,
    required this.rows,
  });
  final String title;
  final int total;
  final List<_DistributionData> rows;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 14),
          for (final row in rows) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${row.count}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : (row.count / total).clamp(0, 1),
                color: row.color,
                backgroundColor: AppTheme.border,
                minHeight: 7,
              ),
            ),
            if (row != rows.last) const SizedBox(height: 12),
          ],
        ],
      ),
    ),
  );
}

class _DepartmentOverview extends StatelessWidget {
  const _DepartmentOverview({required this.items});
  final List<DepartmentStatistics> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const AppEmptyState(
        title: 'No department statistics available',
        description:
            'Department totals will appear when report data is available.',
        icon: Icons.apartment_outlined,
      );
    }
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.departmentName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        _InlineMetric(label: 'Tasks', value: item.totalTasks),
                        _InlineMetric(
                          label: 'Completed',
                          value: item.statusCounts[TaskStatus.completed] ?? 0,
                        ),
                        _InlineMetric(
                          label: 'Overdue',
                          value: item.overdueTasks,
                        ),
                        _InlineMetric(
                          label: 'Completion',
                          value: '${item.completionRate.toStringAsFixed(0)}%',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TeamAssignments extends StatelessWidget {
  const _TeamAssignments({required this.items});
  final List<EmployeeStatistics> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const AppEmptyState(
        title: 'No team assignments to show',
        description: 'Employee assignment totals will appear when report data is available.',
        icon: Icons.groups_outlined,
      );
    }
    return Card(
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            ListTile(
              title: Text(items[index].employeeName),
              subtitle: Text(
                '${items[index].assignedTaskCount} assigned · '
                '${items[index].responsibleTaskCount} responsible · '
                '${items[index].statusCounts[TaskStatus.pending] ?? 0} pending · '
                '${items[index].statusCounts[TaskStatus.inProgress] ?? 0} in progress',
              ),
              trailing: Text('${items[index].overdueAssignedTasks} overdue'),
            ),
            if (index < items.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _EmployeeTaskPreview extends StatelessWidget {
  const _EmployeeTaskPreview({
    required this.tasks,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onTaskTap,
    required this.onViewAll,
  });
  final List<ManagedTask> tasks;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRetry;
  final ValueChanged<ManagedTask> onTaskTap;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    if (isLoading && tasks.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (errorMessage != null && tasks.isEmpty) {
      return AppErrorState(message: errorMessage!, onRetry: onRetry);
    }
    if (tasks.isEmpty) {
      return Card(
        child: AppEmptyState(
          title: 'No assigned tasks yet',
          description: 'Tasks assigned to you will appear here.',
          icon: Icons.task_alt_outlined,
          actionLabel: 'Open my tasks',
          onAction: onViewAll,
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          for (final task in tasks.take(4))
            ListTile(
              title: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        AppStatusBadge(
                          label: task.status.label,
                          tone: _statusTone(task.status),
                        ),
                        AppPriorityBadge(
                          label: task.priority.label,
                          tone: _priorityTone(task.priority),
                        ),
                      ],
                    ),
                    if (_taskDueLabel(context, task) case final dueLabel?) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            _isOverdue(task)
                                ? Icons.warning_amber_rounded
                                : Icons.event_outlined,
                            size: 15,
                            color: _isOverdue(task)
                                ? AppTheme.error
                                : AppTheme.secondaryText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            dueLabel,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: _isOverdue(task)
                                      ? AppTheme.error
                                      : AppTheme.secondaryText,
                                  fontWeight: _isOverdue(task)
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onTaskTap(task),
            ),
          const Divider(height: 1),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onViewAll,
              child: const Text('View all tasks'),
            ),
          ),
        ],
      ),
    );
  }
}

AppTaskStatusTone _statusTone(TaskStatus status) => switch (status) {
  TaskStatus.pending => AppTaskStatusTone.pending,
  TaskStatus.inProgress => AppTaskStatusTone.inProgress,
  TaskStatus.onHold => AppTaskStatusTone.onHold,
  TaskStatus.completed => AppTaskStatusTone.completed,
  TaskStatus.cancelled => AppTaskStatusTone.cancelled,
};

AppTaskPriorityTone _priorityTone(TaskPriority priority) => switch (priority) {
  TaskPriority.low => AppTaskPriorityTone.low,
  TaskPriority.medium => AppTaskPriorityTone.medium,
  TaskPriority.high => AppTaskPriorityTone.high,
  TaskPriority.urgent => AppTaskPriorityTone.urgent,
};

class _QuickAction {
  const _QuickAction(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.actions});
  final List<_QuickAction> actions;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final action in actions)
        OutlinedButton.icon(
          onPressed: action.onTap,
          icon: Icon(action.icon),
          label: Text(action.label),
        ),
    ],
  );
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric({required this.label, required this.value});
  final String label;
  final Object value;

  @override
  Widget build(BuildContext context) => RichText(
    text: TextSpan(
      style: Theme.of(context).textTheme.bodySmall,
      children: [
        TextSpan(text: '$label: '),
        TextSpan(
          text: '$value',
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
