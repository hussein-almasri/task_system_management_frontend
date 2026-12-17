import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/models/managed_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';

class TaskAssignmentSheet extends StatefulWidget {
  const TaskAssignmentSheet({
    super.key,
    required this.task,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final ManagedTask task;
  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<TaskAssignmentSheet> createState() => _TaskAssignmentSheetState();
}

class _TaskAssignmentSheetState extends State<TaskAssignmentSheet> {
  List<TaskAssignment> _assignments = const [];
  List<ManagedUser> _users = const [];
  Set<int> _selectedIds = {};
  int? _responsibleUserId;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  bool _logoutForExpiredSessionStarted = false;

  List<ManagedUser> get _eligibleUsers => _users
      .where(
        (candidate) =>
            candidate.status.apiValue == 'active' &&
            candidate.roleName == 'employee' &&
            candidate.departmentId != null &&
            (widget.user.role == AppRole.admin ||
                candidate.departmentId == widget.user.department?.id),
      )
      .toList(growable: false);

  Set<int> get _existingIds =>
      _assignments.map((assignment) => assignment.userId).toSet();

  Set<int> get _invalidExistingIds =>
      _existingIds.difference(_eligibleUsers.map((user) => user.id).toSet());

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
      final assignments = await widget.repository.getAssignments(
        widget.task.id,
      );
      final users = await widget.userManagementRepository.getUsers();
      if (mounted) {
        setState(() {
          _assignments = assignments;
          _users = users;
          _selectedIds = assignments.map((item) => item.userId).toSet();
          final responsible = assignments.where((item) => item.isResponsible);
          _responsibleUserId = responsible.isNotEmpty
              ? responsible.first.userId
              : assignments.isEmpty
              ? null
              : assignments.first.userId;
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

  void _toggleUser(ManagedUser user, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(user.id);
        _responsibleUserId ??= user.id;
      } else {
        _selectedIds.remove(user.id);
        if (_responsibleUserId == user.id) {
          _responsibleUserId = _selectedIds.isEmpty ? null : _selectedIds.first;
        }
      }
    });
  }

  Future<void> _save() async {
    final responsibleId = _responsibleUserId;
    if (_selectedIds.isEmpty ||
        responsibleId == null ||
        !_selectedIds.contains(responsibleId) ||
        _invalidExistingIds.isNotEmpty) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.repository.assignUsers(
        taskId: widget.task.id,
        userIds: _selectedIds.toList(growable: false),
        responsibleUserId: responsibleId,
      );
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
    } on FormatException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final eligibleUsers = _eligibleUsers;
    final invalidExistingIds = _invalidExistingIds;
    final isValidSelection =
        _selectedIds.isNotEmpty &&
        _responsibleUserId != null &&
        _selectedIds.contains(_responsibleUserId) &&
        invalidExistingIds.isEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Manage assignees',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              widget.user.role == AppRole.admin
                  ? 'Choose active employees from any department.'
                  : 'Choose active employees in your department.',
              style: const TextStyle(color: AppTheme.mutedText),
            ),
            const SizedBox(height: 4),
            const Text(
              'Select one or more employees, then choose one responsible lead.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Card(
              color: AppTheme.informationBackground,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppTheme.information,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Current assignees cannot be removed through the available API.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildBody(eligibleUsers, invalidExistingIds)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _isSaving || !isValidSelection ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save assignments'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    List<ManagedUser> eligibleUsers,
    Set<int> invalidExistingIds,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (invalidExistingIds.isNotEmpty) {
      return ListView(
        children: [
          const Card(
            color: AppTheme.errorBackground,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'One or more existing assignees are no longer active or eligible. '
                'The available API cannot remove them, so assignments cannot be updated.',
                style: TextStyle(color: AppTheme.errorText),
              ),
            ),
          ),
          ..._assignments.map(
            (assignment) => ListTile(
              title: Text(assignment.user?.name ?? 'User ${assignment.userId}'),
              trailing: assignment.isResponsible
                  ? const Chip(label: Text('Responsible'))
                  : null,
            ),
          ),
        ],
      );
    }
    if (eligibleUsers.isEmpty) {
      return const Center(
        child: Text('No active employees are available to assign.'),
      );
    }
    return RadioGroup<int>(
      groupValue: _responsibleUserId,
      onChanged: (value) {
        if (value != null && _selectedIds.contains(value)) {
          setState(() => _responsibleUserId = value);
        }
      },
      child: ListView(
        children: eligibleUsers.map(_buildUserOption).toList(growable: false),
      ),
    );
  }

  Widget _buildUserOption(ManagedUser user) {
    final selected = _selectedIds.contains(user.id);
    final isExisting = _existingIds.contains(user.id);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: selected,
        onChanged: isExisting
            ? null
            : (value) => _toggleUser(user, value ?? false),
      ),
      title: Text(user.displayName),
      subtitle: Text(
        '${user.displayEmail} · ${user.departmentName ?? 'No department'}',
      ),
      trailing: IgnorePointer(
        ignoring: !selected,
        child: Radio<int>(value: user.id),
      ),
      onTap: isExisting ? null : () => _toggleUser(user, !selected),
    );
  }
}
