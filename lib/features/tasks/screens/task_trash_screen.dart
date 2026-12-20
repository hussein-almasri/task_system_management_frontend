import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/core/widgets/app_design_components.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';

class TaskTrashScreen extends StatefulWidget {
  const TaskTrashScreen({
    super.key,
    required AuthUser user,
    required TaskManagementRepository repository,
    required Future<void> Function() onLogout,
  })  : _user = user,
        _repository = repository,
        _onLogout = onLogout;

  final AuthUser _user;
  final TaskManagementRepository _repository;
  final Future<void> Function() _onLogout;

  @override
  State<TaskTrashScreen> createState() => _TaskTrashScreenState();
}

class _TaskTrashScreenState extends State<TaskTrashScreen> {
  final _searchController = TextEditingController();
  List<ManagedTask> _tasks = const [];
  String? _searchQuery;
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isRestoring = false;
  bool _isArchiving = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _debounce = Timer(const Duration(milliseconds: 500), _onDebouncedSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _onDebouncedSearch() {
    if (_searchController.text.isNotEmpty) {
      _load(search: _searchController.text);
    } else {
      _load();
    }
  }

  Future<void> _load({String? search, TaskStatus? status, TaskPriority? priority}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final tasks = await _repository.getTrashedTasks(
        search: search ?? _searchQuery,
        status: status ?? _statusFilter,
        priority: priority ?? _priorityFilter,
      );
      if (mounted) {
        setState(() {
          _tasks = tasks;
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
    if (exception.statusCode == 401 && !_isLoading) {
      _isLoading = true;
      unawaited(widget._onLogout());
    }
  }

  void _showRestoreConfirm(ManagedTask task) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context).restore),
        content: Text(
          AppLocalizations.of(context)
              .archiveConfirmDescription
              .replaceAll('task', 'task'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => _performRestore(task),
            child: Text(AppLocalizations.of(context).restore),
          ),
        ],
      ),
    );
  }

  Future<void> _performRestore(ManagedTask task) async {
    if (_isRestoring) return;
    setState(() => _isRestoring = true);
    try {
      final restored = await _repository.restoreTask(task.id);
      if (!mounted) return;
      setState(() {
        _isRestoring = false;
        _tasks.remove(task);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task restored successfully')),
      );
      unawaited(_load());
    } on ApiException catch (exception) {
      if (!mounted) return;
      setState(() => _isRestoring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedError(
              context,
              exception.message,
              statusCode: exception.statusCode,
            ),
          ),
        ),
      );
    } on AppException catch (exception) {
      if (!mounted) return;
      setState(() => _isRestoring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedError(context, exception.message))),
      );
    }
  }

  Future<void> _performArchive(ManagedTask task) async {
    if (_isArchiving) return;
    setState(() => _isArchiving = true);
    try {
      final archived = await _repository.forceArchiveTask(task.id);
      if (!mounted) return;
      setState(() => _isArchiving = false);
      _tasks.remove(task);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task archived successfully')),
      );
      unawaited(_load());
    } on ApiException catch (exception) {
      if (!mounted) return;
      setState(() => _isArchiving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedError(
              context,
              exception.message,
              statusCode: exception.statusCode,
            ),
          ),
        ),
      );
    } on AppException catch (exception) {
      if (!mounted) return;
      setState(() => _isArchiving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedError(context, exception.message))),
      );
    }
  }

  List<ManagedTask> _filterTasks(
    List<ManagedTask> tasks, {
    String? query,
    TaskStatus? status,
    TaskPriority? priority,
  }) {
    return tasks.where((task) {
      final matchesQuery = query == null ||
          query.isEmpty ||
          task.title.toLowerCase().contains(query.toLowerCase());
      final matchesStatus =
          status == null || task.status == status;
      final matchesPriority =
          priority == null || task.priority == priority;
      return matchesQuery && matchesStatus && matchesPriority;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _filterTasks(
      _tasks,
      query: _searchController.text.isNotEmpty ? _searchController.text : null,
      status: _statusFilter,
      priority: _priorityFilter,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).trashTasks),
        actions: [
          if (canManageTasks(widget._user))
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'refresh') {
                  unawaited(_load());
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'refresh',
                  child: ListTile(
                    leading: Icon(Icons.refresh),
                    title: Text('Refresh'),
                  ),
                ),
              ],
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context).searchTasks,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: AppLocalizations.of(context).clearSearch,
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  onChanged: (_) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 500), _onDebouncedSearch);
                  },
                ),
                const SizedBox(height: 8),
                if (canManageTasks(widget._user)) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TaskStatus?>(
                          initialValue: _statusFilter,
                          decoration: InputDecoration(
                            labelText:
                                AppLocalizations.of(context).statusLabel,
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
                          onChanged: (value) =>
                              setState(() => _statusFilter = value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<TaskPriority?>(
                          initialValue: _priorityFilter,
                          decoration: InputDecoration(
                            labelText:
                                AppLocalizations.of(context).priorityLabel,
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
                          onChanged: (value) =>
                              setState(() => _priorityFilter = value),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Expanded(
                  child: _buildBody(filteredTasks),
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
      return AppEmptyState(
        title: AppLocalizations.of(context).noTasks,
        icon: Icons.task_outlined,
        actionLabel: null,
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
          return _TaskTrashCard(
            task: task,
            onRestore: () => _showRestoreConfirm(task),
            onForceArchive: () => _performArchive(task),
          );
        },
      ),
    );
  }

  class _TaskTrashCard extends StatelessWidget {
    const _TaskTrashCard({
      required this.task,
      required this.onRestore,
      required this.onForceArchive,
    });

    final ManagedTask task;
    final VoidCallback onRestore;
    final VoidCallback onForceArchive;

    @override
    Widget build(BuildContext context) {
      final responsible = task.responsibleAssignee?.user?.name;
      final dueDate = task.dueDate;
      final overdue = _isTaskOverdue(task);

      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          onTap: () {},
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      label: AppLocalizations.of(context)
                          .taskStatus(task.status),
                      tone: switch (task.status) {
                        TaskStatus.pending => AppTaskStatusTone.pending,
                        TaskStatus.inProgress => AppTaskStatusTone.inProgress,
                        TaskStatus.onHold => AppTaskStatusTone.onHold,
                        TaskStatus.completed => AppTaskStatusTone.completed,
                        TaskStatus.cancelled => AppTaskStatusTone.cancelled,
                      },
                    ),
                    AppPriorityBadge(
                      label: AppLocalizations.of(context)
                              .prioritySuffix(
                                  AppLocalizations.of(context)
                                      .taskPriority(task.priority))
                          : '',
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
                            ? '${AppLocalizations.of(context).overdue} · ${intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag()).format(dueDate)}'
                            : intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
                                .format(dueDate),
                        style: TextStyle(
                          color: overdue ? AppTheme.error : AppTheme.secondaryText,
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
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canRestoreTask(widget._user, task))
                IconButton(
                  icon: Icon(
                    Icons.restore,
                    color: AppTheme.primary,
                  ),
                  tooltip: AppLocalizations.of(context).restoreTooltip,
                  onPressed: onRestore,
                ),
              if (canForceArchiveTask(widget._user, task))
                IconButton(
                  icon: Icon(
                    Icons.archive,
                    color: AppTheme.error,
                  ),
                  tooltip: AppLocalizations.of(context).forceArchiveTooltip,
                  onPressed: onForceArchive,
                ),
            ],
          ),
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
    final now = DateTime.now();
    return DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    ).isBefore(DateTime(now.year, now.month, now.day));
  }
}

// Helper extensions
extension TaskTrashX on ManagedTask {
  bool get canRestore =>
      status == TaskStatus.cancelled || status == TaskStatus.completed ||
      /* soft-deleted tasks have deleted_at set */ true;

  bool get canForceArchive =>
      status.isNotOneOf([TaskStatus.completed, TaskStatus.cancelled]);
}

extension AuthUserX on AuthUser {
  bool get canManageTasks =>
      role == AppRole.admin || role == AppRole.departmentManager;

  bool canRestoreTask(ManagedTask task) {
    if (role == AppRole.admin) return true;
    if (role == AppRole.departmentManager) {
      return task.department?.id == department?.id;
    }
    return false;
  }

  bool canForceArchiveTask(ManagedTask task) {
    if (role == AppRole.admin) return true;
    if (role == AppRole.departmentManager) {
      return task.department?.id == department?.id;
    }
    return false;
  }

  bool canViewArchives() {
    if (role == AppRole.admin) return true;
    if (role == AppRole.departmentManager) {
      return true; // Managers can view all archives per backend logic
    }
    return false;
  }
}