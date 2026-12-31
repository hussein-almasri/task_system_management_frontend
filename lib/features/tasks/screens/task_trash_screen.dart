import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../core/widgets/app_filter_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';

class TaskTrashScreen extends StatefulWidget {
  const TaskTrashScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<TaskTrashScreen> createState() => _TaskTrashScreenState();
}

class _TaskTrashScreenState extends State<TaskTrashScreen> {
  final _searchController = TextEditingController();
  List<ManagedTask> _tasks = const [];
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
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load({String? search, TaskStatus? status, TaskPriority? priority}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final tasks = await widget.repository.getTrashedTasks(
        search: search ?? '',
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
    if (exception.statusCode == 401) {
      unawaited(widget.onLogout());
    }
  }

  Future<void> _performRestore(ManagedTask task) async {
    if (_isRestoring) return;
    setState(() => _isRestoring = true);
    try {
      await widget.repository.restoreTask(task.id);
      if (!mounted) return;
      setState(() {
        _isRestoring = false;
        _tasks.remove(task);
      });
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.taskRestored)),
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
      await widget.repository.forceArchiveTask(task.id);
      if (!mounted) return;
      setState(() {
        _isArchiving = false;
        _tasks.remove(task);
      });
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.taskArchived)),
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

  bool _canManageTasks(AuthUser user) =>
      user.role == AppRole.admin || user.role == AppRole.departmentManager;

  bool _canRestoreOrArchive(ManagedTask task) {
    if (widget.user.role == AppRole.admin) return true;
    if (widget.user.role == AppRole.departmentManager) {
      return task.department?.id == widget.user.department?.id;
    }
    return false;
  }

  int get _activeFilterCount =>
      (_statusFilter != null ? 1 : 0) + (_priorityFilter != null ? 1 : 0);

  /// Opens the organized filter bottom sheet.
  ///
  /// The sheet only edits local draft values; trash filters stay client-side
  /// and are committed through the existing `setState` path on Apply, while
  /// Reset restores the exact default filter state inside the sheet.
  Future<void> _openFilterSheet() async {
    final l10n = AppLocalizations.of(context);
    final applied = (_statusFilter, _priorityFilter);
    var statusFilter = _statusFilter;
    var priorityFilter = _priorityFilter;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return AppFilterSheet(
              title: l10n.filters,
              sections: [
                AppFilterSection(
                  title: l10n.filterSectionStatusPriority,
                  children: [
                    DropdownButtonFormField<TaskStatus?>(
                      initialValue: statusFilter,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.statusLabel),
                      items: [
                        DropdownMenuItem<TaskStatus?>(
                          value: null,
                          child: Text(l10n.allStatuses),
                        ),
                        ...TaskStatus.values.map(
                          (status) => DropdownMenuItem<TaskStatus?>(
                            value: status,
                            child: Text(switch (status) {
                              TaskStatus.pending => l10n.pending,
                              TaskStatus.inProgress => l10n.inProgress,
                              TaskStatus.onHold => l10n.onHold,
                              TaskStatus.completed => l10n.completed,
                              TaskStatus.cancelled => l10n.cancelled,
                            }),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => statusFilter = value),
                    ),
                    DropdownButtonFormField<TaskPriority?>(
                      initialValue: priorityFilter,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.priorityLabel),
                      items: [
                        DropdownMenuItem<TaskPriority?>(
                          value: null,
                          child: Text(l10n.allPriorities),
                        ),
                        ...TaskPriority.values.map(
                          (priority) => DropdownMenuItem<TaskPriority?>(
                            value: priority,
                            child: Text(switch (priority) {
                              TaskPriority.low => l10n.low,
                              TaskPriority.medium => l10n.medium,
                              TaskPriority.high => l10n.high,
                              TaskPriority.urgent => l10n.urgent,
                            }),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => priorityFilter = value),
                    ),
                  ],
                ),
              ],
              onReset: () => setSheetState(() {
                statusFilter = null;
                priorityFilter = null;
              }),
              onApply: () {
                Navigator.of(sheetContext).pop();
                if ((statusFilter, priorityFilter) == applied) return;
                if (!mounted) return;
                setState(() {
                  _statusFilter = statusFilter;
                  _priorityFilter = priorityFilter;
                });
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredTasks = _tasks.where((task) {
      final query = _searchController.text.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          task.title.toLowerCase().contains(query);
      final matchesStatus = _statusFilter == null || task.status == _statusFilter;
      final matchesPriority = _priorityFilter == null || task.priority == _priorityFilter;
      return matchesQuery && matchesStatus && matchesPriority;
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trashTasks),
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
                          labelText: l10n.searchTasks,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          _debounce = Timer(const Duration(milliseconds: 500), () {
                            unawaited(_load());
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      if (_canManageTasks(widget.user))
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FilledButton.icon(
                            onPressed: _openFilterSheet,
                            icon: const Icon(Icons.tune, size: 18),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.filters),
                                if (_activeFilterCount > 0) ...[
                                  const SizedBox(width: AppSpacing.sm),
                                  Badge(
                                    backgroundColor: AppTheme.surface,
                                    textColor: AppTheme.navy,
                                    label: Text('$_activeFilterCount'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildBody(filteredTasks, l10n),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<ManagedTask> tasks, AppLocalizations l10n) {
    if (_isLoading && _tasks.isEmpty) {
      return const AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _tasks.isEmpty) {
      return AppRefreshableState(
        onRefresh: () => _load(),
        child: AppErrorState(
          message: errorMessage,
          actionLabel: l10n.tryAgain,
          onRetry: () => unawaited(_load()),
        ),
      );
    }
    if (tasks.isEmpty) {
      return AppRefreshableState(
        onRefresh: () => _load(),
        child: AppEmptyState(
          title: l10n.noTasks,
          icon: Icons.task_outlined,
          actionLabel: null,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: tasks.length + (errorMessage == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (errorMessage != null) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _InlineError(message: errorMessage, onRetry: _load),
              );
            }
            index--;
          }
          final task = tasks[index];
          final canRestoreArchive = _canRestoreOrArchive(task);
          return _TrashCard(
            task: task,
            onRestore: () => _showRestoreConfirm(task),
            onForceArchive: () => _performArchive(task),
            canRestoreArchive: canRestoreArchive,
          );
        },
      ),
    );
  }

  void _showRestoreConfirm(ManagedTask task) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.restore),
        content: Text(l10n.archiveConfirmDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performRestore(task);
            },
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: AppTheme.errorText, fontSize: 12),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(l10n.retry),
        ),
      ],
    );
  }
}

class _TrashCard extends StatelessWidget {
  const _TrashCard({
    required this.task,
    required this.onRestore,
    required this.onForceArchive,
    required this.canRestoreArchive,
  });

  final ManagedTask task;
  final VoidCallback onRestore;
  final VoidCallback onForceArchive;
  final bool canRestoreArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final responsible = task.responsibleAssignee?.user?.name;
    final dueDate = task.dueDate;
    final overdue = _isTaskOverdue(task);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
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
                    label: switch (task.status) {
                      TaskStatus.pending => l10n.pending,
                      TaskStatus.inProgress => l10n.inProgress,
                      TaskStatus.onHold => l10n.onHold,
                      TaskStatus.completed => l10n.completed,
                      TaskStatus.cancelled => l10n.cancelled,
                    },
                    tone: switch (task.status) {
                      TaskStatus.pending => AppTaskStatusTone.pending,
                      TaskStatus.inProgress => AppTaskStatusTone.inProgress,
                      TaskStatus.onHold => AppTaskStatusTone.onHold,
                      TaskStatus.completed => AppTaskStatusTone.completed,
                      TaskStatus.cancelled => AppTaskStatusTone.cancelled,
                    },
                  ),
                  AppPriorityBadge(
                    label: switch (task.priority) {
                      TaskPriority.low => l10n.low,
                      TaskPriority.medium => l10n.medium,
                      TaskPriority.high => l10n.high,
                      TaskPriority.urgent => l10n.urgent,
                    },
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
                '${task.department?.name ?? l10n.noDepartment}'
                ' · ${task.creator?.name ?? l10n.creatorUnavailable}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (dueDate != null) ...[
                const SizedBox(height: 5),
                // Wrap instead of Row: identical single-line rendering when the
                // due date fits, but flows onto a second line instead of
                // overflowing the card on narrow screens / large text scales.
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      overdue ? Icons.warning_amber_rounded : Icons.event_outlined,
                      size: 15,
                      color: overdue ? AppTheme.error : AppTheme.secondaryText,
                    ),
                    Text(
                      overdue
                          ? '${l10n.overdue} · ${intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(dueDate)}'
                          : intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(dueDate),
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
                  '${l10n.responsible}: $responsible',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canRestoreArchive)
              IconButton(
                icon: Icon(Icons.restore, color: AppTheme.information),
                tooltip: l10n.restoreTooltip,
                onPressed: onRestore,
              ),
            if (canRestoreArchive)
              IconButton(
                icon: Icon(Icons.archive, color: AppTheme.error),
                tooltip: l10n.forceArchiveTooltip,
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
  return DateTime(dueDate.year, dueDate.month, dueDate.day)
      .isBefore(DateTime(now.year, now.month, now.day));
}