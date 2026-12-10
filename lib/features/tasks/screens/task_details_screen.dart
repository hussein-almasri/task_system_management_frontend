import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import 'task_assignment_sheet.dart';
import 'task_form_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.taskId,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final int taskId;
  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  ManagedTask? _task;
  List<TaskHistoryEntry> _history = const [];
  bool _isLoading = true;
  bool _isChangingStatus = false;
  bool _isDeleting = false;
  String? _errorMessage;
  String? _historyError;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final task = await widget.repository.getTask(widget.taskId);
      if (!mounted) {
        return;
      }
      setState(() {
        _task = task;
        _isLoading = false;
      });
      await _loadHistory();
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _historyError = null);
    try {
      final history = await widget.repository.getHistory(widget.taskId);
      if (mounted) {
        setState(() => _history = history);
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401 && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _changeStatus(TaskStatus? status) async {
    final task = _task;
    if (task == null || status == null || status == task.status) {
      return;
    }
    setState(() => _isChangingStatus = true);
    try {
      await widget.repository.updateStatus(task.id, status);
      await _load();
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } on FormatException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isChangingStatus = false);
      }
    }
  }

  Future<void> _editTask() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
          task: task,
        ),
      ),
    );
    if (updated == true) {
      await _load();
    }
  }

  Future<void> _manageAssignments() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TaskAssignmentSheet(
        task: task,
        user: widget.user,
        repository: widget.repository,
        userManagementRepository: widget.userManagementRepository,
        onLogout: widget.onLogout,
      ),
    );
    if (updated == true) {
      await _load();
    }
  }

  Future<void> _confirmDelete() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text(
          '“${task.title}” will be removed from task lists. '
          'Its history and related records will be retained.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete task'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    setState(() => _isDeleting = true);
    try {
      await widget.repository.deleteTask(task.id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final canManage = canManageTasks(widget.user);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
        actions: [
          if (task != null && canManage)
            IconButton(
              tooltip: 'Manage assignees',
              onPressed: _manageAssignments,
              icon: const Icon(Icons.group_add_outlined),
            ),
          if (task != null && canManage)
            IconButton(
              tooltip: 'Edit task',
              onPressed: _isDeleting ? null : _editTask,
              icon: const Icon(Icons.edit_outlined),
            ),
          if (task != null && canManage)
            IconButton(
              tooltip: 'Delete task',
              onPressed: _isDeleting ? null : _confirmDelete,
              icon: _isDeleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && task == null
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null && task == null
            ? _DetailsMessage(message: _errorMessage!, onRetry: _load)
            : task == null
            ? const Center(child: Text('Task not found.'))
            : _buildDetails(task),
      ),
    );
  }

  Widget _buildDetails(ManagedTask task) {
    final canManage = canManageTasks(widget.user);
    final canChangeStatus = canUpdateTaskStatus(widget.user, task);
    final transitions = taskStatusTransitions[task.status] ?? const [];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          task.title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _DetailChip(task.status.label),
            _DetailChip('${task.priority.label} priority'),
          ],
        ),
        const SizedBox(height: 16),
        if (canChangeStatus)
          DropdownButtonFormField<TaskStatus>(
            key: ValueKey('status-${task.id}-${task.status.apiValue}'),
            initialValue: task.status,
            decoration: const InputDecoration(labelText: 'Update status'),
            items: [
              DropdownMenuItem<TaskStatus>(
                value: task.status,
                child: Text(task.status.label),
              ),
              ...transitions.map(
                (status) => DropdownMenuItem<TaskStatus>(
                  value: status,
                  child: Text(status.label),
                ),
              ),
            ],
            onChanged: _isChangingStatus ? null : _changeStatus,
          ),
        const SizedBox(height: 20),
        _SectionCard(title: 'Description', children: [Text(task.description)]),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Task information',
          children: [
            _InfoRow(
              label: 'Department',
              value: task.department?.name ?? 'Unavailable',
            ),
            _InfoRow(
              label: 'Created by',
              value: task.creator?.name ?? 'Unavailable',
            ),
            _InfoRow(label: 'Created', value: _formatDateTime(task.createdAt)),
            _InfoRow(label: 'Due date', value: _formatDate(task.dueDate)),
            if (task.commentsCount != null)
              _InfoRow(label: 'Comments', value: task.commentsCount.toString()),
            if (task.attachmentsCount != null)
              _InfoRow(
                label: 'Attachments',
                value: task.attachmentsCount.toString(),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Assigned users',
          trailing: canManage
              ? TextButton.icon(
                  onPressed: _manageAssignments,
                  icon: const Icon(Icons.manage_accounts_outlined),
                  label: const Text('Manage'),
                )
              : null,
          children: task.assignments.isEmpty
              ? [const Text('No users are assigned yet.')]
              : task.assignments
                    .map((assignment) {
                      final name =
                          assignment.user?.name ?? 'User ${assignment.userId}';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          assignment.isResponsible
                              ? Icons.star
                              : Icons.person_outline,
                          color: assignment.isResponsible
                              ? AppTheme.navyLight
                              : AppTheme.mutedText,
                        ),
                        title: Text(name),
                        subtitle: assignment.user?.email == null
                            ? null
                            : Text(assignment.user!.email!),
                        trailing: assignment.isResponsible
                            ? const Chip(
                                label: Text('Responsible'),
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                      );
                    })
                    .toList(growable: false),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'History',
          children: [
            if (_historyError != null)
              _HistoryError(message: _historyError!, onRetry: _loadHistory)
            else if (_history.isEmpty)
              const Text('No task history is available.')
            else
              ..._history.map(_buildHistoryEntry),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryEntry(TaskHistoryEntry entry) {
    final userName = entry.user?.name;
    final beforeAfter = [?entry.oldValue, ?entry.newValue].join(' → ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history, color: AppTheme.navyLight),
      title: Text(_humanizeAction(entry.action)),
      subtitle: Text(
        [?userName, if (beforeAfter.isNotEmpty) beforeAfter].join(' · '),
      ),
      trailing: entry.createdAt == null
          ? null
          : Text(_formatDate(entry.createdAt)),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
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

class _DetailChip extends StatelessWidget {
  const _DetailChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
      backgroundColor: const Color(0xFFEAF0F7),
    );
  }
}

class _DetailsMessage extends StatelessWidget {
  const _DetailsMessage({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry history'),
        ),
      ],
    );
  }
}

String _humanizeAction(String action) => action
    .split('_')
    .map(
      (part) =>
          part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}',
    )
    .join(' ');

String _formatDate(DateTime? date) {
  if (date == null) {
    return 'Not set';
  }
  final local = date.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

String _formatDateTime(DateTime? date) {
  if (date == null) {
    return 'Unavailable';
  }
  return _formatDate(date);
}
