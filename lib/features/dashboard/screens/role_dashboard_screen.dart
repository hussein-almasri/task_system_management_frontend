import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_values.dart';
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
  List<ManagedTask> _upcomingTasks = const [];
  bool _upcomingLoading = false;
  String? _upcomingError;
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
    if (_isEmployee) {
      unawaited(_loadTasks());
      unawaited(_loadUpcomingTasks());
    }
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
      final page = await widget.taskRepository.getTasks();
      final tasks = List.of(page.tasks)..sort(_compareDashboardTasks);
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

  Future<void> _loadUpcomingTasks() async {
    if (mounted) {
      setState(() {
        _upcomingLoading = true;
        _upcomingError = null;
      });
    }
    try {
      final tasks = (await widget.taskRepository.getUpcomingTasks()).toList();
      if (mounted) setState(() => _upcomingTasks = tasks);
    } on ApiException catch (error) {
      if (error.statusCode == 401 && !_logoutForExpiredSessionStarted) {
        _logoutForExpiredSessionStarted = true;
        unawaited(widget.onLogout());
      }
      if (mounted) setState(() => _upcomingError = error.message);
    } on AppException catch (error) {
      if (mounted) setState(() => _upcomingError = error.message);
    } on FormatException catch (error) {
      if (mounted) setState(() => _upcomingError = error.message);
    } finally {
      if (mounted) setState(() => _upcomingLoading = false);
    }
  }

  Future<void> _refresh() async {
    await Future.wait([
      _reportsController.load(),
      if (_isEmployee) _loadTasks(),
      if (_isEmployee) _loadUpcomingTasks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _reportsController,
      builder: (context, _) {
        final state = _reportsController.state;
        return Scaffold(
          appBar: AppBar(title: Text(AppLocalizations.of(context).overview)),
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
                            SizedBox(
                              height: 260,
                              child: AppLoadingState(
                                message: AppLocalizations.of(context)
                                    .loadingOverview,
                              ),
                            )
                          else if (state.report == null)
                            AppErrorState(
                              message:
                                  state.errorMessage ??
                                  AppLocalizations.of(context).unavailableData,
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
    final l10n = AppLocalizations.of(context);
    final items = switch (widget.user.role) {
      AppRole.admin => [
        _KpiData(
          l10n.totalTasks,
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          l10n.completedLabel,
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          l10n.pendingLabel,
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          l10n.inProgressLabel,
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          l10n.overdueLabel,
          overview.overdueTasks,
          Icons.warning_amber_outlined,
          AppTheme.error,
        ),
      ],
      AppRole.departmentManager => [
        _KpiData(
          l10n.departmentTasks,
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          l10n.completedLabel,
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          l10n.pendingLabel,
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          l10n.inProgressLabel,
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          l10n.overdueLabel,
          overview.overdueTasks,
          Icons.warning_amber_outlined,
          AppTheme.error,
        ),
      ],
      AppRole.employee => [
        _KpiData(
          l10n.assignedTasks,
          overview.totalTasks,
          Icons.task_alt_outlined,
          AppTheme.navy,
        ),
        _KpiData(
          l10n.pendingLabel,
          overview.pendingTasks,
          Icons.schedule_outlined,
          AppTheme.statusPending,
        ),
        _KpiData(
          l10n.inProgressLabel,
          overview.inProgressTasks,
          Icons.autorenew,
          AppTheme.information,
        ),
        _KpiData(
          l10n.completedLabel,
          overview.completedTasks,
          Icons.check_circle_outline,
          AppTheme.success,
        ),
        _KpiData(
          l10n.overdueLabel,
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
        title: AppLocalizations.of(context).statusLabel,
        total: report.overview.totalTasks,
        rows: [
          for (final status in TaskStatus.values)
            _DistributionData(
              AppLocalizations.of(context).taskStatus(status),
              _statusCount(report, status),
              _statusColor(status),
            ),
        ],
      ),
      const SizedBox(height: 18),
      _DistributionSection(
        title: AppLocalizations.of(context).priorityLabel,
        total: report.overview.totalTasks,
        rows: [
          for (final priority in TaskPriority.values)
            _DistributionData(
              AppLocalizations.of(context).taskPriority(priority),
              _priorityCount(report, priority),
              _priorityColor(priority),
            ),
        ],
      ),
      const SizedBox(height: 26),
      AppSectionHeader(
        title: AppLocalizations.of(context).departments,
        subtitle: AppLocalizations.of(context).companyTaskTotals,
      ),
      const SizedBox(height: 12),
      _DepartmentOverview(items: report.departmentStatistics ?? const []),
      const SizedBox(height: 26),
      AppSectionHeader(title: AppLocalizations.of(context).quickActions),
      const SizedBox(height: 12),
      _QuickActions(
        actions: [
          _QuickAction(
            AppLocalizations.of(context).createTask,
            Icons.add_task,
            _createTask,
          ),
          _QuickAction(
            AppLocalizations.of(context).manageUsers,
            Icons.people_outline,
            _manageUsers,
          ),
          _QuickAction(
            AppLocalizations.of(context).manageDepartments,
            Icons.apartment_outlined,
            _manageDepartments,
          ),
          _QuickAction(
            AppLocalizations.of(context).viewReports,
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
            title: AppLocalizations.of(context).departmentTaskStatus,
            total: report.overview.totalTasks,
            rows: [
              for (final status in TaskStatus.values)
                _DistributionData(
                  AppLocalizations.of(context).taskStatus(status),
                  _statusCount(report, status),
                  _statusColor(status),
                ),
            ],
          ),
          const SizedBox(height: 18),
          _DistributionSection(
            title: AppLocalizations.of(context).departmentTaskPriority,
            total: report.overview.totalTasks,
            rows: [
              for (final priority in TaskPriority.values)
                _DistributionData(
                  AppLocalizations.of(context).taskPriority(priority),
                  _priorityCount(report, priority),
                  _priorityColor(priority),
                ),
            ],
          ),
          const SizedBox(height: 26),
          AppSectionHeader(
            title: AppLocalizations.of(context).teamAssignments,
            subtitle: AppLocalizations.of(context).teamAssignmentsDescription,
          ),
          const SizedBox(height: 12),
          _TeamAssignments(items: report.employeeStatistics),
          const SizedBox(height: 26),
          AppSectionHeader(title: AppLocalizations.of(context).quickActions),
          const SizedBox(height: 12),
          _QuickActions(
            actions: [
              _QuickAction(
                AppLocalizations.of(context).createTask,
                Icons.add_task,
                _createTask,
              ),
              _QuickAction(
                AppLocalizations.of(context).departmentTasksAction,
                Icons.task_alt_outlined,
                widget.onViewTasks,
              ),
              _QuickAction(
                AppLocalizations.of(context).viewReports,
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
          AppSectionHeader(
            title: AppLocalizations.of(context).myTasksHeader,
            subtitle: AppLocalizations.of(context).myTasksDescription,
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
          _UpcomingTasksPreview(
            tasks: _upcomingTasks,
            isLoading: _upcomingLoading,
            errorMessage: _upcomingError,
            onRetry: _loadUpcomingTasks,
            onTaskTap: _openTask,
            onViewAll: widget.onViewTasks,
          ),
          const SizedBox(height: 26),
          _QuickActions(
            actions: [
              _QuickAction(
                AppLocalizations.of(context).openMyTasks,
                Icons.task_alt_outlined,
                widget.onViewTasks,
              ),
              _QuickAction(
                AppLocalizations.of(context).viewReports,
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
  final l10n = AppLocalizations.of(context);
  if (_isOverdue(task)) return l10n.overdueWithDate(dateLabel);
  if (difference == 0) return l10n.dueTodayWithDate(dateLabel);
  if (difference == 1) return l10n.dueTomorrowWithDate(dateLabel);
  if (difference <= 7) return l10n.dueInDaysWithDate(difference, dateLabel);
  return l10n.dueDateWithDate(dateLabel);
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (user.role) {
      AppRole.admin =>
        '${AppLocalizations.of(context).appRole(user.role)} · ${AppLocalizations.of(context).companyOverview}',
      AppRole.departmentManager =>
        '${AppLocalizations.of(context).appRole(user.role)} · ${user.department?.name ?? AppLocalizations.of(context).departmentNotAssigned}',
      AppRole.employee =>
        '${AppLocalizations.of(context).appRole(user.role)}${user.department == null ? '' : ' · ${user.department!.name}'}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).welcomeUser(user.name),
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
            intl.NumberFormat.decimalPattern(
              Localizations.localeOf(context).toLanguageTag(),
            ).format(item.value),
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
                  intl.NumberFormat.decimalPattern(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(row.count),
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
      return AppEmptyState(
        title: AppLocalizations.of(context).noDepartmentStatistics,
        description: AppLocalizations.of(context)
            .departmentStatisticsDescription,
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
                        _InlineMetric(
                          label: AppLocalizations.of(context).tasksLabel,
                          value: item.totalTasks,
                        ),
                        _InlineMetric(
                          label: AppLocalizations.of(context).completedLabel,
                          value: item.statusCounts[TaskStatus.completed] ?? 0,
                        ),
                        _InlineMetric(
                          label: AppLocalizations.of(context).overdueLabel,
                          value: item.overdueTasks,
                        ),
                        _InlineMetric(
                          label: AppLocalizations.of(context).completion,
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
      return AppEmptyState(
        title: AppLocalizations.of(context).noTeamAssignments,
        description: AppLocalizations.of(context)
            .teamAssignmentsEmptyDescription,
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
                '${AppLocalizations.of(context).assignedCount(items[index].assignedTaskCount)} · '
                '${AppLocalizations.of(context).responsibleCount(items[index].responsibleTaskCount)} · '
                '${AppLocalizations.of(context).pendingCount(items[index].statusCounts[TaskStatus.pending] ?? 0)} · '
                '${AppLocalizations.of(context).inProgressCount(items[index].statusCounts[TaskStatus.inProgress] ?? 0)}',
              ),
              trailing: Text(
                AppLocalizations.of(context)
                    .overdueTasks(items[index].overdueAssignedTasks),
              ),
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
      return Card(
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
          title: AppLocalizations.of(context).noAssignedTasks,
          description: AppLocalizations.of(context).assignedTasksAppear,
          icon: Icons.task_alt_outlined,
          actionLabel: AppLocalizations.of(context).openMyTasks,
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
                          label: AppLocalizations.of(context)
                              .taskStatus(task.status),
                          tone: _statusTone(task.status),
                        ),
                        AppPriorityBadge(
                          label: AppLocalizations.of(context)
                              .taskPriority(task.priority),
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
              trailing: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
              ),
              onTap: () => onTaskTap(task),
            ),
          const Divider(height: 1),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onViewAll,
              child: Text(AppLocalizations.of(context).viewAllTasks),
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

class _UpcomingTasksPreview extends StatelessWidget {
  const _UpcomingTasksPreview({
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
      return Card(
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
          title: AppLocalizations.of(context).noUpcomingTasks,
          description: AppLocalizations.of(context).upcomingTasksEmptyDescription,
          icon: Icons.schedule_outlined,
          actionLabel: AppLocalizations.of(context).openMyTasks,
          onAction: onViewAll,
        ),
      );
    }
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: AppLocalizations.of(context).upcomingTasks,
            subtitle: AppLocalizations.of(context).upcomingTasksDescription,
          ),
          const SizedBox(height: 12),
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
                          label: AppLocalizations.of(context)
                              .taskStatus(task.status),
                          tone: _statusTone(task.status),
                        ),
                        AppPriorityBadge(
                          label: AppLocalizations.of(context)
                              .taskPriority(task.priority),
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
              trailing: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
              ),
              onTap: () => onTaskTap(task),
            ),
          const Divider(height: 1),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onViewAll,
              child: Text(AppLocalizations.of(context).viewAllTasks),
            ),
          ),
        ],
      ),
    );
  }
}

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
