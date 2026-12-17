import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../auth/models/auth_user.dart';
import '../data/department_repository.dart';
import '../models/department.dart';

class DepartmentFormScreen extends StatefulWidget {
  const DepartmentFormScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.onLogout,
    this.department,
  });

  final AuthUser user;
  final DepartmentRepository repository;
  final Future<void> Function() onLogout;
  final Department? department;

  @override
  State<DepartmentFormScreen> createState() => _DepartmentFormScreenState();
}

class _DepartmentFormScreenState extends State<DepartmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  final Map<String, String> _fieldErrors = {};
  bool _isSaving = false;

  bool get _isEditing => widget.department != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.department?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.department?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(_fieldErrors.clear);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    try {
      if (_isEditing) {
        await widget.repository.updateDepartment(
          id: widget.department!.id,
          name: name,
          description: description.isEmpty ? null : description,
        );
      } else {
        await widget.repository.createDepartment(
          name: name,
          description: description.isEmpty ? null : description,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        unawaited(widget.onLogout());
      }
      if (mounted) {
        setState(() {
          _fieldErrors.addAll(
            exception.fieldErrors.map(
              (key, messages) => MapEntry(
                key,
                messages.isEmpty ? exception.message : messages.first,
              ),
            ),
          );
        });
        if (exception.fieldErrors.isEmpty) {
          _showError(exception.message);
        }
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

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Enter a department name.';
    }
    if (name.length > 255) {
      return 'Department name must be 255 characters or fewer.';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if ((value?.trim().length ?? 0) > 255) {
      return 'Description must be 255 characters or fewer.';
    }
    return null;
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.role != AppRole.admin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit department' : 'Create department'),
        ),
        body: Center(
          child: Text(
            AppLocalizations.of(context).fromEnglishSource(
              'You do not have permission to manage departments.',
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit department' : 'Create department'),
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
                            ? 'Update department information'
                            : 'Add a department',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AppSectionHeader(
                        title: AppLocalizations.of(context)
                            .fromEnglishSource('Department information'),
                        subtitle: AppLocalizations.of(context).fromEnglishSource(
                          'Add a recognizable name and optional description.',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 255,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Department name'),
                          prefixIcon: const Icon(Icons.apartment_outlined),
                          errorText: _fieldErrors['name'],
                        ),
                        validator: _validateName,
                        onChanged: (_) => _clearFieldError('name'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 255,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Description (optional)'),
                          alignLabelWithHint: true,
                          errorText: _fieldErrors['description'],
                        ),
                        validator: _validateDescription,
                        onChanged: (_) => _clearFieldError('description'),
                      ),
                      if (_fieldErrors['department'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _fieldErrors['department']!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _isSaving ? null : _save,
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
                                    ? 'Save changes'
                                    : 'Create department',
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
}
