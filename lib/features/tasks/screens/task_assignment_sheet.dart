import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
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
  bool _isRemoving = false;
  int? _removingUserId;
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

  bool _canRemoveUser(TaskAssignment assignment) {
    if (widget.user.role == AppRole.admin || widget.user.role == AppRole.departmentManager) {
      return true;
    }
    return false;
  }

  Future<void> _confirmRemoveUser(TaskAssignment assignment) async {
    if (!_canRemoveUser(assignment)) {
      return;
    }
    final isResponsible = assignment.isResponsible;
    final hasOtherResponsible = _assignments.any(
      (a) => a.isResponsible && a.userId != assignment.userId,
    );
    if (isResponsible && !hasOtherResponsible) {
      _showError(AppLocalizations.of(context).cannotRemoveResponsible);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).removeAssignee),
        content: Text(
          '${AppLocalizations.of(context).removeAssigneeConfirm} "${assignment.user?.name ?? assignment.userId}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: _isRemoving ? null : () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).remove),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _performRemoveUser(assignment);
    }
  }

  Future<void> _performRemoveUser(TaskAssignment assignment) async {
    setState(() {
      _isRemoving = true;
      _removingUserId = assignment.userId;
    });
    try {
      await widget.repository.removeUser(
        taskId: widget.task.id,
        userId: assignment.userId,
      );
      if (mounted) {
        await _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).assigneeRemoved),
          ),
        );
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exception.fieldErrors.isNotEmpty
                  ? exception.fieldErrors.values.first.first
                  : exception.message,
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } on AppException catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.message),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } on FormatException catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.message),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRemoving = false;
          _removingUserId = null;
        });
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
      padding: EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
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
                    AppLocalizations.of(context).manageAssignees,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).close,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              widget.user.role == AppRole.admin
                  ? AppLocalizations.of(context).assigneeScopeAnyDepartment
                  : AppLocalizations.of(context).assigneeScopeDepartment,
              style: const TextStyle(color: AppTheme.mutedText),
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context).assignmentTip,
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
                        AppLocalizations.of(context).assigneeApiLimit,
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
                  : Text(AppLocalizations.of(context).createAssignment),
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
      return Center(child: CircularProgressIndicator());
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
              label: Text(AppLocalizations.of(context).tryAgain),
            ),
          ],
        ),
      );
    }
    if (invalidExistingIds.isNotEmpty) {
      return ListView(
        children: [
          Card(
            color: AppTheme.errorBackground,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                AppLocalizations.of(context).assigneeIneligible,
                style: TextStyle(color: AppTheme.errorText),
              ),
            ),
          ),
          ..._assignments.map(
            (assignment) => ListTile(
              title: Text(
                assignment.user?.name ??
                    AppLocalizations.of(context).unknownUser(assignment.userId),
              ),
              trailing: assignment.isResponsible
                  ? Chip(label: Text(AppLocalizations.of(context).responsible))
                  : null,
            ),
          ),
        ],
      );
    }
    if (eligibleUsers.isEmpty) {
      return Center(
        child: Text(AppLocalizations.of(context).noActiveEmployees),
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
        children: eligibleUsers
            .map(
              (user) {
                final assignment = _assignments.where(
                  (a) => a.userId == user.id,
                ).isNotEmpty
                    ? _assignments.firstWhere((a) => a.userId == user.id)
                    : null;
                return _buildUserOption(user, assignment);
              },
            )
            .toList(growable: false),
      ),
    );
  }

  Widget _buildUserOption(ManagedUser user, TaskAssignment? assignment) {
    final selected = _selectedIds.contains(user.id);
    final isExisting = assignment != null;
    final isRemovingThis = _removingUserId == user.id;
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
        '${user.displayEmail} · ${user.departmentName ?? AppLocalizations.of(context).noDepartmentOption}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isExisting && _canRemoveUser(assignment))
            IconButton(
              tooltip: AppLocalizations.of(context).removeAssignee,
              onPressed: _isRemoving || isRemovingThis
                  ? null
                  : () => _confirmRemoveUser(assignment),
              icon: isRemovingThis
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.remove_circle_outline, color: AppTheme.error),
            ),
          IgnorePointer(
            ignoring: !selected || isExisting,
            child: Radio<int>(value: user.id),
          ),
        ],
      ),
      onTap: isExisting ? null : () => _toggleUser(user, !selected),
    );
  }
}
