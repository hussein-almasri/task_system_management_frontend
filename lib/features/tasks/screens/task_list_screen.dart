import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_values.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/models/managed_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import 'task_details_screen.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();
  List<ManagedTask> _tasks = const [];
  TaskPage? _taskPage;
  TaskStatus? _status;
  TaskPriority? _priority;
  List<ManagedUser> _employees = const [];
  int? _assignedTo;
  bool? _overdue;
  String? _sortBy;
  String? _sortDirection;
  bool _isLoading = true;
  String? _errorMessage;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadEmployees());
    unawaited(_load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({int page = 1}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final pageResult = await widget.repository.getTasks(
        page: page,
        perPage: 15,
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        status: _status,
        priority: _priority,
        assignedTo: _assignedTo,
        overdue: _overdue,
        sortBy: _sortBy,
        sortDirection: _sortDirection,
      );
      if (mounted) {
        setState(() {
          _taskPage = pageResult;
          _tasks = pageResult.tasks;
          _isLoading = false;
        });
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(
            context,
            exception.message,
            statusCode: exception.statusCode,
          );
          _isLoading = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401 && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _loadEmployees() async {
    try {
      final employees = await widget.userManagementRepository.getUsers();
      if (mounted) {
        setState(() {
          _employees = employees
              .where((u) => u.roleId == 3) // employee role ID
              .toList();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _employees = const [];
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    if (_taskPage == null || !_taskPage!.hasNextPage || _isLoading) return;
    await _load(page: _taskPage!.currentPage + 1);
  }

  Future<void> _loadPreviousPage() async {
    if (_taskPage == null || !_taskPage!.hasPreviousPage || _isLoading) return;
    await _load(page: _taskPage!.currentPage - 1);
  }

  Future<void> _openTask(ManagedTask task) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskDetailsScreen(
          taskId: task.id,
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    await _load();
  }

  Future<void> _createTask() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (created == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = filterTasks(
      _tasks,
      query: _searchController.text,
      status: _status,
      priority: _priority,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).tasks),
        actions: [
          if (canCreateTasks(widget.user))
            IconButton(
              tooltip: AppLocalizations.of(context).createTaskTooltip,
              onPressed: _createTask,
              icon: const Icon(Icons.add_task),
            ),
          IconButton(
            tooltip: AppLocalizations.of(context).refreshTasks,
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).searchTasks,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: AppLocalizations.of(context)
                                      .clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _status = null;
                                      _priority = null;
                                      _assignedTo = null;
                                      _overdue = null;
                                      _sortBy = null;
                                      _sortDirection = null;
                                    });
                                    unawaited(_load());
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) => setState(() {
                          _status = null;
                          _priority = null;
                          _assignedTo = null;
                          _overdue = null;
                          _sortBy = null;
                          _sortDirection = null;
                          unawaited(_load());
                        }),
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final statusFilter = Expanded(
                            child: DropdownButtonFormField<TaskStatus?>(
                              initialValue: _status,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                    .statusLabel,
                              ),
                              items: [
                                DropdownMenuItem<TaskStatus?>(
                                  value: null,
                                  child: Text(
                                    AppLocalizations.of(context).allStatuses,
                                  ),
                                ),
                                ...TaskStatus.values.map(
                                  (status) => DropdownMenuItem<TaskStatus?>(
                                    value: status,
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .taskStatus(status),
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _status = value);
                                _sortBy = null;
                                _sortDirection = null;
                                unawaited(_load());
                              },
                            ),
                          );
                          final priorityFilter = Expanded(
                            child: DropdownButtonFormField<TaskPriority?>(
                              initialValue: _priority,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                    .priorityLabel,
                              ),
                              items: [
                                DropdownMenuItem<TaskPriority?>(
                                  value: null,
                                  child: Text(
                                    AppLocalizations.of(context).allPriorities,
                                  ),
                                ),
                                ...TaskPriority.values.map(
                                  (priority) => DropdownMenuItem<TaskPriority?>(
                                    value: priority,
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .taskPriority(priority),
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _priority = value);
                                _sortBy = null;
                                _sortDirection = null;
                                unawaited(_load());
                              },
                            ),
                          );
                          final assignedToFilter = Expanded(
                            child: DropdownButtonFormField<int?>(
                              initialValue: _assignedTo,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                    .assignedToLabel,
                              ),
                              items: [
                                DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text(
                                    AppLocalizations.of(context).allEmployees,
                                  ),
                                ),
                                ..._employees.map(
                                  (employee) => DropdownMenuItem<int?>(
                                    value: employee.id,
                                    child: Text(employee.displayName),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _assignedTo = value);
                                _sortBy = null;
                                _sortDirection = null;
                                unawaited(_load());
                              },
                            ),
                          );
                          final overdueFilter = Expanded(
                            child: DropdownButtonFormField<bool?>(
                              initialValue: _overdue,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context).overdue,
                              ),
                              items: [
                                DropdownMenuItem<bool?>(
                                  value: null,
                                  child: Text(
                                    AppLocalizations.of(context).allStatuses,
                                  ),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: true,
                                  child: Text(AppLocalizations.of(context)
                                      .overdue),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: false,
                                  child: Text(AppLocalizations.of(context)
                                      .notOverdueTasks),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _overdue = value);
                                _sortBy = null;
                                _sortDirection = null;
                                unawaited(_load());
                              },
                            ),
                          );
                          final sortByFilter = Expanded(
                            child: DropdownButtonFormField<String?>(
                              initialValue: _sortBy,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                    .sortByLabel,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(
                                    AppLocalizations.of(context).noSorting,
                                  ),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'created_at',
                                  child: Text(AppLocalizations.of(context)
                                      .sortCreatedAt),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'due_date',
                                  child: Text(AppLocalizations.of(context)
                                      .sortDueDate),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'priority',
                                  child: Text(AppLocalizations.of(context)
                                      .sortPriority),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'status',
                                  child: Text(AppLocalizations.of(context)
                                      .sortStatus),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'title',
                                  child: Text(AppLocalizations.of(context)
                                      .sortTitle),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _sortBy = value);
                                _sortDirection ??= 'asc';
                                unawaited(_load());
                              },
                            ),
                          );
                          final sortDirectionFilter = Expanded(
                            child: DropdownButtonFormField<String?>(
                              initialValue: _sortDirection,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                    .sortDirectionLabel,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: 'asc',
                                  child: Text(AppLocalizations.of(context)
                                      .ascending),
                                ),
                                DropdownMenuItem<String?>(
                                  value: 'desc',
                                  child: Text(AppLocalizations.of(context)
                                      .descending),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _sortDirection = value);
                                unawaited(_load());
                              },
                            ),
                          );
                          if (constraints.maxWidth < 430) {
                            return Column(
                              children: [
                                DropdownButtonFormField<TaskStatus?>(
                                  initialValue: _status,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context)
                                        .statusLabel,
                                  ),
                                  items: [
                                    DropdownMenuItem<TaskStatus?>(
                                      value: null,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .allStatuses,
                                      ),
                                    ),
                                    ...TaskStatus.values.map(
                                      (status) => DropdownMenuItem<TaskStatus?>(
                                        value: status,
                                        child: Text(
                                          AppLocalizations.of(context)
                                              .taskStatus(status),
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _status = value),
                                ),
                                const SizedBox(height: 10),
                                DropdownButtonFormField<TaskPriority?>(
                                  initialValue: _priority,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context)
                                        .priorityLabel,
                                  ),
                                  items: [
                                    DropdownMenuItem<TaskPriority?>(
                                      value: null,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .allPriorities,
                                      ),
                                    ),
                                    ...TaskPriority.values.map(
                                      (priority) =>
                                          DropdownMenuItem<TaskPriority?>(
                                            value: priority,
                                            child: Text(
                                              AppLocalizations.of(context)
                                                  .taskPriority(priority),
                                            ),
                                          ),
                                    ),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _priority = value),
                                ),
                                const SizedBox(height: 10),
                                // No Expanded in this branch: RenderFlex gives
                                // non-flex children an unbounded main axis here,
                                // and flex children would abort the layout pass.
                                sortByFilter.child,
                                const SizedBox(height: 10),
                                sortDirectionFilter.child,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              statusFilter,
                              const SizedBox(width: 10),
                              priorityFilter,
                              assignedToFilter,
                              overdueFilter,
                              sortByFilter,
                              sortDirectionFilter,
                            ],
                          );
                        },
                      ),
                      if (_status != null ||
                          _priority != null ||
                          _assignedTo != null ||
                          _overdue != null ||
                          _sortBy != null ||
                          _sortDirection != null ||
                          _searchController.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (_status case final status?)
                                InputChip(
                                  label: Text(
                                    AppLocalizations.of(context).statusFilter(
                                      AppLocalizations.of(context)
                                          .taskStatus(status),
                                    ),
                                  ),
                                  onDeleted: () {
                                    setState(() => _status = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_priority case final priority?)
                                InputChip(
                                  label: Text(
                                    AppLocalizations.of(context).priorityFilter(
                                      AppLocalizations.of(context)
                                          .taskPriority(priority),
                                    ),
                                  ),
                                  onDeleted: () {
                                    setState(() => _priority = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_assignedTo case final assignedTo?)
                                InputChip(
                                  label: Text(
                                    _employees.firstWhere(
                                      (e) => e.id == assignedTo,
                                      orElse: () => ManagedUser(
                                        id: assignedTo,
                                        name: 'Unknown',
                                        email: '',
                                        status: UserStatus.active,
                                        roleId: 3,
                                        roleName: 'employee',
                                        departmentId: null,
                                        departmentName: null,
                                      ),
                                    ).displayName,
                                  ),
                                  onDeleted: () {
                                    setState(() => _assignedTo = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_overdue case final overdue?)
                                InputChip(
                                  label: Text(
                                    overdue
                                        ? AppLocalizations.of(context)
                                            .overdue
                                        : AppLocalizations.of(context)
                                            .notOverdueTasks,
                                  ),
                                  onDeleted: () {
                                    setState(() => _overdue = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_searchController.text.trim().isNotEmpty)
                                InputChip(
                                  label: Text(
                                    '${AppLocalizations.of(context).search}: ${_searchController.text.trim()}',
                                  ),
                                  onDeleted: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                ),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _status = null;
                                    _priority = null;
                                    _assignedTo = null;
                                    _overdue = null;
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  });
                                },
                                child: Text(
                                  AppLocalizations.of(context).clearAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(child: _buildBody(filteredTasks)),
                if (_taskPage != null && _taskPage!.total > 0)
                  _PaginationControls(
                    currentPage: _taskPage!.currentPage,
                    lastPage: _taskPage!.lastPage,
                    total: _taskPage!.total,
                    perPage: _taskPage!.perPage,
                    onPreviousPage: _taskPage!.hasPreviousPage
                        ? _loadPreviousPage
                        : null,
                    onNextPage: _taskPage!.hasNextPage ? _loadNextPage : null,
                    isLoading: _isLoading,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<ManagedTask> tasks) {
    if (_isLoading && _tasks.isEmpty) {
      return AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _tasks.isEmpty) {
      return AppErrorState(
        message: errorMessage,
        actionLabel: AppLocalizations.of(context).tryAgain,
        onRetry: () => unawaited(_load()),
      );
    }
    if (tasks.isEmpty) {
      final hasFilters =
          _searchController.text.trim().isNotEmpty ||
          _status != null ||
          _priority != null ||
          _assignedTo != null ||
          _overdue != null;
      return AppEmptyState(
        title: hasFilters
            ? AppLocalizations.of(context).searchTaskEmpty
            : AppLocalizations.of(context).noTasks,
        icon: Icons.task_outlined,
        actionLabel: hasFilters
            ? AppLocalizations.of(context).clearFilters
            : null,
        onAction: hasFilters
            ? () {
                _searchController.clear();
                setState(() {
                  _status = null;
                  _priority = null;
                  _assignedTo = null;
                  _overdue = null;
                  _sortBy = null;
                  _sortDirection = null;
                });
                unawaited(_load());
              }
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: tasks.length + (_errorMessage == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (_errorMessage != null) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _InlineTaskError(
                  message: _errorMessage!,
                  onRetry: _load,
                ),
              );
            }
            index--;
          }
          final task = tasks[index];
          return _TaskCard(task: task, onTap: () => _openTask(task));
        },
      ),
    );
  }
}

class _InlineTaskError extends StatelessWidget {
  const _InlineTaskError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    color: AppTheme.errorBackground,
    child: ListTile(
      leading: const Icon(Icons.error_outline, color: AppTheme.error),
      title: Text(message, style: const TextStyle(color: AppTheme.errorText)),
      trailing: IconButton(
        tooltip: AppLocalizations.of(context).retry,
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final ManagedTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsible = task.responsibleAssignee?.user?.name;
    final dueDate = task.dueDate;
    final overdue = _isTaskOverdue(task);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          task.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  AppStatusBadge(
                    label: AppLocalizations.of(context).taskStatus(task.status),
                    tone: switch (task.status) {
                      TaskStatus.pending => AppTaskStatusTone.pending,
                      TaskStatus.inProgress => AppTaskStatusTone.inProgress,
                      TaskStatus.onHold => AppTaskStatusTone.onHold,
                      TaskStatus.completed => AppTaskStatusTone.completed,
                      TaskStatus.cancelled => AppTaskStatusTone.cancelled,
                    },
                  ),
                  AppPriorityBadge(
                    label: AppLocalizations.of(context).prioritySuffix(
                      AppLocalizations.of(context).taskPriority(task.priority),
                    ),
                    tone: switch (task.priority) {
                      TaskPriority.low => AppTaskPriorityTone.low,
                      TaskPriority.medium => AppTaskPriorityTone.medium,
                      TaskPriority.high => AppTaskPriorityTone.high,
                      TaskPriority.urgent => AppTaskPriorityTone.urgent,
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${task.department?.name ?? AppLocalizations.of(context).noDepartment}'
                ' · ${task.creator?.name ?? AppLocalizations.of(context).creatorUnavailable}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (dueDate != null) ...[
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      overdue
                          ? Icons.warning_amber_rounded
                          : Icons.event_outlined,
                      size: 15,
                      color: overdue ? AppTheme.error : AppTheme.secondaryText,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      overdue
                          ? '${AppLocalizations.of(context).overdue} · ${_formatDate(context, dueDate)}'
                          : AppLocalizations.of(context)
                                .dueOn(_formatDate(context, dueDate)),
                      style: TextStyle(
                        color: overdue
                            ? AppTheme.error
                            : AppTheme.secondaryText,
                        fontWeight: overdue ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
              if (responsible != null)
                Text(
                  '${AppLocalizations.of(context).responsible}: $responsible',
                ),
            ],
          ),
        ),
        trailing: Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left
              : Icons.chevron_right,
          color: AppTheme.mutedText,
        ),
      ),
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.isLoading,
  });

  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: isLoading || currentPage <= 1
                ? null
                : onPreviousPage,
            tooltip: l10n.retry,
          ),
          Text(
            '$currentPage / $lastPage',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            'of $total tasks',
            style: const TextStyle(fontSize: 12, color: AppTheme.mutedText),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: isLoading || currentPage >= lastPage
                ? null
                : onNextPage,
            tooltip: l10n.retry,
          ),
        ],
      ),
    );
  }
}

bool _isTaskOverdue(ManagedTask task) {
  final dueDate = task.dueDate;
  if (dueDate == null ||
      task.status == TaskStatus.completed ||
      task.status == TaskStatus.cancelled) {
    return false;
  }
  final due = dueDate.toLocal();
  final now = DateTime.now();
  return DateTime(
    due.year,
    due.month,
    due.day,
  ).isBefore(DateTime(now.year, now.month, now.day));
}

String _formatDate(BuildContext context, DateTime date) =>
    intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .format(date.toLocal());
