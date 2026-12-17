import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../../departments/data/department_repository.dart';
import '../../departments/models/department.dart';
import '../../tasks/models/task.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/models/managed_user.dart';
import '../data/reports_repository.dart';
import '../models/reports_filters.dart';
import '../models/reports_report.dart';
import '../state/reports_controller.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
    this.departmentRepository,
  });

  final AuthUser user;
  final ReportsRepository repository;
  final DepartmentRepository? departmentRepository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ReportsController _controller;
  late ReportsFilters _draftFilters;
  List<Department> _departments = const [];
  List<ManagedUser> _users = const [];
  bool _isLoadingFilterOptions = false;
  String? _filterOptionsError;
  bool _logoutForExpiredSessionStarted = false;

  bool get _isAdmin => widget.user.role == AppRole.admin;
  bool get _canFilterEmployees =>
      widget.user.role == AppRole.admin ||
      widget.user.role == AppRole.departmentManager;

  @override
  void initState() {
    super.initState();
    _draftFilters = ReportsFilters.forUser(widget.user);
    _controller = ReportsController(
      widget.repository,
      initialFilters: _draftFilters,
    )..addListener(_handleControllerState);
    unawaited(_controller.load());
    if (_canFilterEmployees) {
      unawaited(_loadFilterOptions());
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleControllerState)
      ..dispose();
    super.dispose();
  }

  void _handleControllerState() {
    if (_controller.state.sessionExpired && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _loadFilterOptions() async {
    setState(() {
      _isLoadingFilterOptions = true;
      _filterOptionsError = null;
    });

    try {
      final departments = _isAdmin
          ? await widget.departmentRepository!.getDepartments()
          : const <Department>[];
      final users = await widget.userManagementRepository.getUsers();
      if (!mounted) {
        return;
      }
      setState(() {
        _departments = departments;
        _users = users.where((user) => user.roleName == 'employee').toList();
        _isLoadingFilterOptions = false;
      });
    } on ApiException catch (exception) {
      _setFilterOptionsError(localizedError(context, exception.message, statusCode: exception.statusCode));
      if (exception.statusCode == 401) {
        _logoutForExpiredSessionStarted = true;
        unawaited(widget.onLogout());
      }
    } on AppException catch (exception) {
      _setFilterOptionsError(localizedError(context, exception.message));
    } on FormatException {
      _setFilterOptionsError(AppLocalizations.of(context).unknownError);
    }
  }

  void _setFilterOptionsError(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _filterOptionsError = message;
      _isLoadingFilterOptions = false;
    });
  }

  void _updateDraft(ReportsFilters filters) {
    setState(() => _draftFilters = filters);
  }

  Future<void> _chooseDate({required bool isFrom}) async {
    final current = isFrom ? _draftFilters.from : _draftFilters.to;
    final other = isFrom ? _draftFilters.to : _draftFilters.from;
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? other ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) {
      return;
    }
    final date = DateTime(selected.year, selected.month, selected.day);
    _updateDraft(
      isFrom
          ? _draftFilters.copyWith(from: date)
          : _draftFilters.copyWith(to: date),
    );
  }

  Future<void> _applyFilters() async {
    await _controller.applyFilters(_draftFilters);
  }

  Future<void> _resetFilters() async {
    setState(() => _draftFilters = ReportsFilters.forUser(widget.user));
    await _controller.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)
                  .fromEnglishSource('Reports & Analytics'),
            ),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context)
                    .fromEnglishSource('Sign out'),
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  Widget _buildBody(ReportsState state) {
    if (state.status == ReportsStatus.loading && state.report == null) {
      return Center(child: CircularProgressIndicator());
    }
    if (state.status == ReportsStatus.error || state.report == null) {
      return RefreshIndicator(
        onRefresh: _controller.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 100),
            _ErrorNotice(
              message: localizedError(context, state.errorMessage ?? AppLocalizations.of(context).unknownError),
              onRetry: _controller.load,
            ),
          ],
        ),
      );
    }

    final report = state.report!;
    return RefreshIndicator(
      onRefresh: _controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .fromEnglishSource('Task reports'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context).snapshotMetricDescription,
                    style: TextStyle(color: AppTheme.mutedText, height: 1.4),
                  ),
                  if (state.isRefreshing) ...[
                    const SizedBox(height: 14),
                    const LinearProgressIndicator(),
                  ],
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    _ErrorNotice(
                      message: state.errorMessage!,
                      onRetry: _controller.load,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildFilters(state),
                  const SizedBox(height: 20),
                  _ReportsSection(
                    title: AppLocalizations.of(context)
                        .fromEnglishSource('Overview'),
                    child: _OverviewGrid(overview: report.overview),
                  ),
                  const SizedBox(height: 16),
                  _ReportsSection(
                    title: AppLocalizations.of(context)
                        .reportStatusDistribution,
                    child: _DistributionList(
                      rows: [
                        for (final status in TaskStatus.values)
                          _DistributionRow(
                            label: AppLocalizations.of(context).taskStatus(status),
                            count: _statusCount(
                              report.statusDistribution,
                              status,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ReportsSection(
                    title: AppLocalizations.of(context)
                        .reportPriorityDistribution,
                    child: _DistributionList(
                      rows: [
                        for (final priority in TaskPriority.values)
                          _DistributionRow(
                            label: AppLocalizations.of(context).taskPriority(priority),
                            count: _priorityCount(
                              report.priorityDistribution,
                              priority,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ReportsSection(
                    title: AppLocalizations.of(context)
                        .completionTransitions,
                    subtitle: AppLocalizations.of(context).completionTransitionsDescription,
                    child: _CompletionTrend(points: report.completionTrend),
                  ),
                  if (report.departmentStatistics != null) ...[
                    const SizedBox(height: 16),
                    _ReportsSection(
                      title: AppLocalizations.of(context)
                          .departmentStatistics,
                      child: _DepartmentStatisticsList(
                        departments: report.departmentStatistics!,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _ReportsSection(
                    title: AppLocalizations.of(context)
                        .fromEnglishSource('Employee statistics'),
                    subtitle: AppLocalizations.of(context).currentAssignmentsOnly,
                    child: _EmployeeStatisticsList(
                      employees: report.employeeStatistics,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ReportsState state) {
    return _ReportsSection(
      title: AppLocalizations.of(context).fromEnglishSource('Filters'),
      trailing: TextButton.icon(
        onPressed: state.isRefreshing ? null : _resetFilters,
        icon: const Icon(Icons.restart_alt),
        label: Text(AppLocalizations.of(context).fromEnglishSource('Clear')),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isLoadingFilterOptions) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          if (_filterOptionsError != null) ...[
            _ErrorNotice(
              message: _filterOptionsError!,
              onRetry: _loadFilterOptions,
            ),
            const SizedBox(height: 12),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth > 620
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: _DateFilterButton(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('From date'),
                      date: _draftFilters.from,
                      onPressed: () => _chooseDate(isFrom: true),
                      onClear: _draftFilters.from == null
                          ? null
                          : () => _updateDraft(
                              _draftFilters.copyWith(clearFrom: true),
                            ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _DateFilterButton(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('To date'),
                      date: _draftFilters.to,
                      onPressed: () => _chooseDate(isFrom: false),
                      onClear: _draftFilters.to == null
                          ? null
                          : () => _updateDraft(
                              _draftFilters.copyWith(clearTo: true),
                            ),
                    ),
                  ),
                  if (_isAdmin)
                    SizedBox(
                      key: const ValueKey('reports-department-filter'),
                      width: width,
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey(
                          'department-${_draftFilters.departmentId}',
                        ),
                        initialValue: _draftFilters.departmentId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Department'),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              AppLocalizations.of(context)
                                  .fromEnglishSource('All departments'),
                            ),
                          ),
                          for (final department in _departments)
                            DropdownMenuItem<int?>(
                              value: department.id,
                              child: Text(
                                department.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (id) => _updateDraft(
                          _draftFilters.copyWith(
                            departmentId: id,
                            clearDepartment: id == null,
                            clearEmployee: true,
                          ),
                        ),
                      ),
                    )
                  else if (widget.user.role == AppRole.departmentManager)
                    SizedBox(
                      width: width,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Department'),
                        ),
                        child: Text(
                          widget.user.department?.name ?? AppLocalizations.of(context).notAssigned,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if (_canFilterEmployees)
                    SizedBox(
                      key: const ValueKey('reports-employee-filter'),
                      width: width,
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey('employee-${_draftFilters.employeeId}'),
                        initialValue: _draftFilters.employeeId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Employee'),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              AppLocalizations.of(context)
                                  .fromEnglishSource('All employees'),
                            ),
                          ),
                          for (final employee in _availableEmployees)
                            DropdownMenuItem<int?>(
                              value: employee.id,
                              child: Text(
                                employee.displayName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (id) => _updateDraft(
                          _draftFilters.copyWith(
                            employeeId: id,
                            clearEmployee: id == null,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<TaskStatus?>(
                      key: ValueKey(
                        'status-${_draftFilters.status?.apiValue ?? 'all'}',
                      ),
                      initialValue: _draftFilters.status,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Status'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            AppLocalizations.of(context)
                                .fromEnglishSource('All statuses'),
                          ),
                        ),
                        for (final status in TaskStatus.values)
                          DropdownMenuItem<TaskStatus?>(
                            value: status,
                            child: Text(AppLocalizations.of(context).taskStatus(status)),
                          ),
                      ],
                      onChanged: (status) => _updateDraft(
                        _draftFilters.copyWith(
                          status: status,
                          clearStatus: status == null,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<TaskPriority?>(
                      key: ValueKey(
                        'priority-${_draftFilters.priority?.apiValue ?? 'all'}',
                      ),
                      initialValue: _draftFilters.priority,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Priority'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            AppLocalizations.of(context)
                                .fromEnglishSource('All priorities'),
                          ),
                        ),
                        for (final priority in TaskPriority.values)
                          DropdownMenuItem<TaskPriority?>(
                            value: priority,
                            child: Text(AppLocalizations.of(context).taskPriority(priority)),
                          ),
                      ],
                      onChanged: (priority) => _updateDraft(
                        _draftFilters.copyWith(
                          priority: priority,
                          clearPriority: priority == null,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<ReportInterval>(
                      key: ValueKey(
                        'interval-${_draftFilters.interval.apiValue}',
                      ),
                      initialValue: _draftFilters.interval,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Trend interval'),
                      ),
                      items: [
                        for (final interval in ReportInterval.values)
                          DropdownMenuItem<ReportInterval>(
                            value: interval,
                            child: Text(AppLocalizations.of(context).reportInterval(interval)),
                          ),
                      ],
                      onChanged: (interval) {
                        if (interval != null) {
                          _updateDraft(
                            _draftFilters.copyWith(interval: interval),
                          );
                        }
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: state.isRefreshing ? null : _applyFilters,
            icon: const Icon(Icons.filter_alt_outlined),
            label: Text(
              AppLocalizations.of(context).fromEnglishSource('Apply filters'),
            ),
          ),
        ],
      ),
    );
  }

  List<ManagedUser> get _availableEmployees {
    final departmentId = _isAdmin
        ? _draftFilters.departmentId
        : widget.user.department?.id;
    return _users
        .where(
          (employee) =>
              departmentId == null || employee.departmentId == departmentId,
        )
        .toList(growable: false);
  }
}

class _ReportsSection extends StatelessWidget {
  const _ReportsSection({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.overview});

  final ReportsOverview overview;

  @override
  Widget build(BuildContext context) {
    final items = [
      _OverviewItem(
        'Total tasks',
        overview.totalTasks,
        Icons.assignment_outlined,
      ),
      _OverviewItem('Completed', overview.completedTasks, Icons.task_alt),
      _OverviewItem('Pending', overview.pendingTasks, Icons.schedule),
      _OverviewItem('In progress', overview.inProgressTasks, Icons.autorenew),
      _OverviewItem(
        'On hold',
        overview.onHoldTasks,
        Icons.pause_circle_outline,
      ),
      _OverviewItem(
        'Cancelled',
        overview.cancelledTasks,
        Icons.cancel_outlined,
      ),
      _OverviewItem('Overdue', overview.overdueTasks, Icons.warning_amber),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 4
            : constraints.maxWidth >= 520
            ? 3
            : 2;
        final itemWidth = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items)
              SizedBox(
                width: itemWidth,
                child: _OverviewCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _OverviewItem {
  const _OverviewItem(this.label, this.count, this.icon);

  final String label;
  final int count;
  final IconData icon;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.item});

  final _OverviewItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: AppTheme.navy, size: 20),
          const SizedBox(height: 10),
          Text(
            _formatNumber(context, item.count),
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DistributionRow {
  const _DistributionRow({required this.label, required this.count});

  final String label;
  final int count;
}

class _DistributionList extends StatelessWidget {
  const _DistributionList({required this.rows});

  final List<_DistributionRow> rows;

  @override
  Widget build(BuildContext context) {
    final maxCount = rows.fold<int>(
      0,
      (maximum, row) => row.count > maximum ? row.count : maximum,
    );
    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  row.label,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _formatNumber(context, row.count),
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: maxCount == 0 ? 0 : row.count / maxCount,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: const Color(0xFFE9EDF2),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _CompletionTrend extends StatelessWidget {
  const _CompletionTrend({required this.points});

  final List<CompletionTrendPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Text(
        AppLocalizations.of(context).noCompletionTransitions,
        style: TextStyle(color: AppTheme.mutedText),
      );
    }
    final maxCount = points.fold<int>(
      0,
      (maximum, point) =>
          point.completionCount > maximum ? point.completionCount : maximum,
    );
    return Column(
      children: [
        for (final point in points) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  point.period,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _formatNumber(context, point.completionCount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: maxCount == 0 ? 0 : point.completionCount / maxCount,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: const Color(0xFFE9EDF2),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _DepartmentStatisticsList extends StatelessWidget {
  const _DepartmentStatisticsList({required this.departments});

  final List<DepartmentStatistics> departments;

  @override
  Widget build(BuildContext context) {
    if (departments.isEmpty) {
      return Text(
        AppLocalizations.of(context).fromEnglishSource(
          'No department statistics for the selected filters.',
        ),
        style: TextStyle(color: AppTheme.mutedText),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < departments.length; index++) ...[
          _DepartmentStatisticsCard(department: departments[index]),
          if (index < departments.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _DepartmentStatisticsCard extends StatelessWidget {
  const _DepartmentStatisticsCard({required this.department});

  final DepartmentStatistics department;

  @override
  Widget build(BuildContext context) {
    return _StatisticsCard(
      title: department.departmentName,
      lines: [
        AppLocalizations.of(context).totalTasksMetric(
          department.totalTasks,
        ),
        for (final status in TaskStatus.values)
          AppLocalizations.of(context).statusMetric(
            AppLocalizations.of(context).taskStatus(status),
            department.statusCounts[status] ?? 0,
          ),
        AppLocalizations.of(context).overdueTasksMetric(department.overdueTasks),
        AppLocalizations.of(context).completionRate(
          department.completionRate.toStringAsFixed(2),
        ),
      ],
    );
  }
}

class _EmployeeStatisticsList extends StatelessWidget {
  const _EmployeeStatisticsList({required this.employees});

  final List<EmployeeStatistics> employees;

  @override
  Widget build(BuildContext context) {
    if (employees.isEmpty) {
      return Text(
        AppLocalizations.of(
          context,
        ).fromEnglishSource('No employee statistics for the selected filters.'),
        style: TextStyle(color: AppTheme.mutedText),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < employees.length; index++) ...[
          _EmployeeStatisticsCard(employee: employees[index]),
          if (index < employees.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _EmployeeStatisticsCard extends StatelessWidget {
  const _EmployeeStatisticsCard({required this.employee});

  final EmployeeStatistics employee;

  @override
  Widget build(BuildContext context) {
    return _StatisticsCard(
      title: employee.employeeName,
      lines: [
        AppLocalizations.of(context).assignedTasksMetric(employee.assignedTaskCount),
        AppLocalizations.of(context).responsibleTasksMetric(employee.responsibleTaskCount),
        for (final status in TaskStatus.values)
          AppLocalizations.of(context).statusMetric(
            AppLocalizations.of(context).taskStatus(status),
            employee.statusCounts[status] ?? 0,
          ),
        AppLocalizations.of(context).overdueAssignedTasksMetric(employee.overdueAssignedTasks),
      ],
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: const TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                line,
                style: const TextStyle(color: AppTheme.mutedText, height: 1.3),
              ),
            ),
        ],
      ),
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({
    required this.label,
    required this.date,
    required this.onPressed,
    this.onClear,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onPressed;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateText = date == null
        ? AppLocalizations.of(context).anyDate
        : intl.DateFormat.yMMMd(locale).format(date!.toLocal());
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  dateText,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.navy),
                ),
              ),
            ),
          ),
          if (onClear != null)
            IconButton(
              tooltip: AppLocalizations.of(context).clearDate(label),
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
            ),
          IconButton(
            tooltip: 'Choose $label',
            visualDensity: VisualDensity.compact,
            onPressed: onPressed,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
          ),
        ],
      ),
    );
  }
}

String _formatNumber(BuildContext context, num value) =>
    intl.NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(value);

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5C6AA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB54708)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppTheme.navy)),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              AppLocalizations.of(context).fromEnglishSource('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

int _statusCount(List<StatusDistribution> distribution, TaskStatus status) {
  for (final item in distribution) {
    if (item.status == status) {
      return item.count;
    }
  }
  return 0;
}

int _priorityCount(
  List<PriorityDistribution> distribution,
  TaskPriority priority,
) {
  for (final item in distribution) {
    if (item.priority == priority) {
      return item.count;
    }
  }
  return 0;
}
