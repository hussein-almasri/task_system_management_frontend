import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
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
  TaskStatus? _status;
  TaskPriority? _priority;
  bool _isLoading = true;
  String? _errorMessage;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final tasks = await widget.repository.getTasks();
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

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401 && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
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
        title: const Text('Tasks'),
        actions: [
          if (canCreateTasks(widget.user))
            IconButton(
              tooltip: 'Create task',
              onPressed: _createTask,
              icon: const Icon(Icons.add_task),
            ),
          IconButton(
            tooltip: 'Refresh tasks',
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
                          labelText: 'Search tasks by title',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<TaskStatus?>(
                              initialValue: _status,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                              ),
                              items: [
                                const DropdownMenuItem<TaskStatus?>(
                                  value: null,
                                  child: Text('All statuses'),
                                ),
                                ...TaskStatus.values.map(
                                  (status) => DropdownMenuItem<TaskStatus?>(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _status = value),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<TaskPriority?>(
                              initialValue: _priority,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Priority',
                              ),
                              items: [
                                const DropdownMenuItem<TaskPriority?>(
                                  value: null,
                                  child: Text('All priorities'),
                                ),
                                ...TaskPriority.values.map(
                                  (priority) => DropdownMenuItem<TaskPriority?>(
                                    value: priority,
                                    child: Text(priority.label),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _priority = value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(filteredTasks)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<ManagedTask> tasks) {
    if (_isLoading && _tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _tasks.isEmpty) {
      return _TaskListMessage(
        message: errorMessage,
        actionLabel: 'Try again',
        onAction: _load,
      );
    }
    if (tasks.isEmpty) {
      final hasFilters =
          _searchController.text.trim().isNotEmpty ||
          _status != null ||
          _priority != null;
      return _TaskListMessage(
        message: hasFilters
            ? 'No tasks match these filters.'
            : 'No tasks available.',
        actionLabel: hasFilters ? 'Clear filters' : null,
        onAction: hasFilters
            ? () {
                _searchController.clear();
                setState(() {
                  _status = null;
                  _priority = null;
                });
              }
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: tasks.length,
        itemBuilder: (context, index) =>
            _TaskCard(task: tasks[index], onTap: () => _openTask(tasks[index])),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final ManagedTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsible = task.responsibleAssignee?.user?.name;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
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
                  _InfoChip(task.status.label),
                  _InfoChip('${task.priority.label} priority'),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${task.department?.name ?? 'Department unavailable'}'
                ' · ${task.creator?.name ?? 'Creator unavailable'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (task.dueDate != null)
                Text('Due ${_formatDate(task.dueDate!)}'),
              if (responsible != null) Text('Responsible: $responsible'),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.mutedText),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      side: BorderSide.none,
      backgroundColor: const Color(0xFFEAF0F7),
      labelStyle: const TextStyle(
        color: AppTheme.navy,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _TaskListMessage extends StatelessWidget {
  const _TaskListMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
