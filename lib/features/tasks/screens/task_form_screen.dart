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

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
    this.task,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;
  final ManagedTask? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  final Map<String, String> _fieldErrors = {};
  List<UserDepartmentOption> _departments = const [];
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  int? _departmentId;
  bool _isLoadingDepartments = false;
  bool _isSaving = false;
  String? _departmentError;
  bool _logoutForExpiredSessionStarted = false;

  bool get _isEditing => widget.task != null;
  bool get _isAdmin => widget.user.role == AppRole.admin;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
    _departmentId = task?.departmentId;
    if (_isAdmin) {
      unawaited(_loadDepartments());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _isLoadingDepartments = true;
      _departmentError = null;
    });
    try {
      final departments = await widget.userManagementRepository
          .getDepartments();
      if (mounted) {
        setState(() {
          _departments = departments;
          _isLoadingDepartments = false;
        });
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _departmentError = localizedError(
            context,
            exception.message,
            statusCode: exception.statusCode,
          );
          _isLoadingDepartments = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _departmentError = localizedError(context, exception.message);
          _isLoadingDepartments = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _departmentError = localizedError(context, exception.message);
          _isLoadingDepartments = false;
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

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null && mounted) {
      setState(() {
        _dueDate = selectedDate;
        _fieldErrors.remove('due_date');
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(_fieldErrors.clear);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_isAdmin && _departmentId == null) {
      setState(
        () =>
            _fieldErrors['department_id'] = AppLocalizations.of(context)
                .selectDepartmentError,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();
      if (_isEditing) {
        await widget.repository.updateTask(
          id: widget.task!.id,
          title: title,
          description: description,
          priority: _priority,
          dueDate: _dueDate,
          departmentId: _isAdmin ? _departmentId : null,
        );
      } else {
        await widget.repository.createTask(
          title: title,
          description: description,
          priority: _priority,
          dueDate: _dueDate,
          departmentId: _isAdmin ? _departmentId : null,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _fieldErrors.addAll(
            exception.fieldErrors.map(
              (key, messages) =>
                  MapEntry(key, AppLocalizations.of(context).validationFailed),
            ),
          );
        });
        if (exception.fieldErrors.isEmpty) {
          _showError(
            localizedError(
              context,
              exception.message,
              statusCode: exception.statusCode,
            ),
          );
        }
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(localizedError(context, exception.message));
      }
    } on FormatException catch (exception) {
      if (mounted) {
        _showError(localizedError(context, exception.message));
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

  String? _validateRequired(String? value, String label) {
    return value == null || value.trim().isEmpty
        ? AppLocalizations.of(context).enterTaskField(
            label == 'title'
                ? AppLocalizations.of(context).taskTitle.toLowerCase()
                : AppLocalizations.of(context).description.toLowerCase(),
          )
        : null;
  }

  String? _validateTitle(String? value) {
    final requiredError = _validateRequired(value, 'title');
    if (requiredError != null) {
      return requiredError;
    }
    return value!.trim().length > 255
        ? AppLocalizations.of(context).titleTooLong
        : null;
  }

  @override
  Widget build(BuildContext context) {
    if (!canManageTasks(widget.user) ||
        (!_isEditing && !canCreateTasks(widget.user))) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing
                ? AppLocalizations.of(context).editTask
                : AppLocalizations.of(context).createTask,
          ),
        ),
        body: Center(
          child: Text(AppLocalizations.of(context).permissionTaskManage),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? AppLocalizations.of(context).editTask
              : AppLocalizations.of(context).createTask,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isEditing
                            ? AppLocalizations.of(context).updateTaskInfo
                            : AppLocalizations.of(context).addTask,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AppSectionHeader(
                        title: AppLocalizations.of(context).taskInformation,
                        subtitle: AppLocalizations.of(context)
                            .sectionTaskSubtitle,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 255,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).taskTitle,
                          prefixIcon: const Icon(Icons.task_alt),
                          errorText: _fieldErrors['title'],
                        ),
                        validator: _validateTitle,
                        onChanged: (_) => _clearFieldError('title'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 4,
                        maxLines: 8,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).description,
                          alignLabelWithHint: true,
                          errorText: _fieldErrors['description'],
                        ),
                        validator: (value) =>
                            _validateRequired(value, 'description'),
                        onChanged: (_) => _clearFieldError('description'),
                      ),
                      const SizedBox(height: 22),
                      AppSectionHeader(
                        title: AppLocalizations.of(context)
                            .schedulingDepartment,
                        subtitle: AppLocalizations.of(context)
                            .sectionScheduleSubtitle,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<TaskPriority>(
                        initialValue: _priority,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).priorityLabel,
                          errorText: _fieldErrors['priority'],
                        ),
                        items: TaskPriority.values
                            .map(
                              (priority) => DropdownMenuItem<TaskPriority>(
                                value: priority,
                                child: Text(
                                  AppLocalizations.of(context)
                                      .taskPriority(priority),
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _priority = value;
                              _fieldErrors.remove('priority');
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .dueDateOptional,
                          border: OutlineInputBorder(),
                          errorText: _fieldErrors['due_date'],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _selectDueDate,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    _dueDate == null
                                        ? AppLocalizations.of(context).noDueDate
                                        : _formatDate(context, _dueDate!),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: _dueDate == null
                                  ? AppLocalizations.of(context).chooseDueDate
                                  : AppLocalizations.of(context).clearDueDate,
                              onPressed: _dueDate == null
                                  ? _selectDueDate
                                  : () => setState(() {
                                      _dueDate = null;
                                      _fieldErrors.remove('due_date');
                                    }),
                              icon: Icon(
                                _dueDate == null
                                    ? Icons.calendar_month_outlined
                                    : Icons.close,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_isAdmin) _buildDepartmentField(),
                      if (!_isAdmin)
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).department,
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            widget.user.department?.name ??
                                AppLocalizations.of(context)
                                    .yourDepartmentUnavailable,
                          ),
                        ),
                      if (!_isAdmin) const SizedBox(height: 8),
                      if (_fieldErrors['task'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _fieldErrors['task']!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _isSaving || _isLoadingDepartments
                            ? null
                            : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditing
                                    ? AppLocalizations.of(context).saveChanges
                                    : AppLocalizations.of(context).createTask,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentField() {
    final error = _departmentError;
    if (error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton.icon(
            onPressed: _isLoadingDepartments ? null : _loadDepartments,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context).retry),
          ),
        ],
      );
    }
    if (_isLoadingDepartments) {
      return const LinearProgressIndicator();
    }
    return DropdownButtonFormField<int>(
      initialValue: _departmentId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context).department,
        prefixIcon: const Icon(Icons.business_outlined),
        errorText: _fieldErrors['department_id'],
      ),
      items: _departments
          .map(
            (department) => DropdownMenuItem<int>(
              value: department.id,
              child: Text(department.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(growable: false),
      validator: (value) => value == null
          ? AppLocalizations.of(context).selectDepartmentError
          : null,
      onChanged: (value) => setState(() {
        _departmentId = value;
        _fieldErrors.remove('department_id');
      }),
    );
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }
}

String _formatDate(BuildContext context, DateTime date) =>
    intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .format(date.toLocal());
