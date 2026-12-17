import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../auth/models/auth_user.dart';
import '../data/user_management_repository.dart';
import '../models/managed_user.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({
    super.key,
    required this.admin,
    required this.repository,
    required this.onLogout,
    required this.roles,
    required this.departments,
    this.user,
  });

  final AuthUser admin;
  final UserManagementRepository repository;
  final Future<void> Function() onLogout;
  final List<UserRoleOption> roles;
  final List<UserDepartmentOption> departments;
  final ManagedUser? user;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final Map<String, String> _fieldErrors = {};
  int? _roleId;
  int? _departmentId;
  bool _isSaving = false;
  bool _passwordVisible = false;

  bool get _isEditing => widget.user != null;
  UserRoleOption? get _selectedRole {
    for (final role in widget.roles) {
      if (role.id == _roleId) {
        return role;
      }
    }
    return null;
  }

  bool get _departmentRequired {
    final name = _selectedRole?.name;
    return name != null && name != 'admin';
  }

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _nameController = TextEditingController(text: user?.name.trim() ?? '');
    _emailController = TextEditingController(text: user?.email.trim() ?? '');
    _roleId = user?.roleId;
    _departmentId = user?.departmentId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _fieldErrors.clear();
    });
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }
    final role = _selectedRole;
    if (role == null || !_isSupportedRole(role.name)) {
      setState(
        () =>
            _fieldErrors['role_id'] = AppLocalizations.of(context)
                .selectSupportedRole,
      );
      return;
    }
    if (_departmentRequired && _departmentId == null) {
      setState(
        () =>
            _fieldErrors['department_id'] = AppLocalizations.of(context)
                .selectDepartmentError,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await widget.repository.updateUser(
          id: widget.user!.id,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          roleId: role.id,
          departmentId: role.name == 'admin' ? null : _departmentId,
          password: _passwordController.text.isEmpty
              ? null
              : _passwordController.text,
        );
      } else {
        await widget.repository.createUser(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          roleId: role.id,
          departmentId: role.name == 'admin' ? null : _departmentId,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        unawaited(_logoutForExpiredSession());
      }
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
        }
      }
    } on AppException catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, exception.message))),
        );
      }
    } on FormatException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).userSavedReadError),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _logoutForExpiredSession() async {
    await widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.admin.role != AppRole.admin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing
                ? AppLocalizations.of(context).editUser
                : AppLocalizations.of(context).createUser,
          ),
        ),
        body: Center(
          child: Text(
            AppLocalizations.of(
              context,
            ).fromEnglishSource('You do not have permission to manage users.'),
          ),
        ),
      );
    }

    final roles = widget.roles.where((role) => _isSupportedRole(role.name));
    final departmentsEnabled = _departmentRequired;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? AppLocalizations.of(context).editUser
              : AppLocalizations.of(context).createUser,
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
                            ? AppLocalizations.of(context).updateAccountInfo
                            : AppLocalizations.of(context).addNewAccount,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AppSectionHeader(
                        title: AppLocalizations.of(context)
                            .fromEnglishSource('Account details'),
                        subtitle: AppLocalizations.of(context)
                            .accountIdentityDetails,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).fullName,
                          prefixIcon: const Icon(Icons.person_outline),
                          errorText: _fieldErrors['name'],
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? AppLocalizations.of(context).userNameRequired
                            : null,
                        onChanged: (_) => _clearFieldError('name'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Email address'),
                          prefixIcon: const Icon(Icons.email_outlined),
                          errorText: _fieldErrors['email'],
                        ),
                        validator: _validateEmail,
                        onChanged: (_) => _clearFieldError('email'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_passwordVisible,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          labelText: _isEditing
                              ? AppLocalizations.of(context).newPasswordOptional
                              : AppLocalizations.of(context).password,
                          prefixIcon: const Icon(Icons.lock_outline),
                          errorText: _fieldErrors['password'],
                          suffixIcon: IconButton(
                            tooltip: _passwordVisible
                                ? 'Hide password'
                                : 'Show password',
                            onPressed: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: _validatePassword,
                        onChanged: (_) => _clearFieldError('password'),
                      ),
                      const SizedBox(height: 22),
                      AppSectionHeader(
                        title: AppLocalizations.of(context)
                            .fromEnglishSource('Access and department'),
                        subtitle: AppLocalizations.of(context)
                            .chooseRoleDepartment,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int>(
                        initialValue: _roleId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Role'),
                          prefixIcon: const Icon(Icons.badge_outlined),
                          errorText: _fieldErrors['role_id'],
                        ),
                        items: roles
                            .map(
                              (role) => DropdownMenuItem<int>(
                                value: role.id,
                                child: Text(
                                  AppLocalizations.of(context)
                                      .roleApiName(role.name),
                                ),
                              ),
                            )
                            .toList(),
                        validator: (value) => value == null
                            ? AppLocalizations.of(context).selectRole
                            : null,
                        onChanged: (value) {
                          setState(() {
                            _roleId = value;
                            _departmentId = null;
                            _fieldErrors.remove('role_id');
                            _fieldErrors.remove('department_id');
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int?>(
                        key: ValueKey('department-$_roleId-$_departmentId'),
                        initialValue: departmentsEnabled ? _departmentId : null,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: departmentsEnabled
                              ? AppLocalizations.of(context).department
                              : AppLocalizations.of(context)
                                    .departmentNotRequiredForAdmins,
                          prefixIcon: const Icon(Icons.business_outlined),
                          errorText: _fieldErrors['department_id'],
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              AppLocalizations.of(context)
                                  .fromEnglishSource('Select a department'),
                            ),
                          ),
                          ...widget.departments.map(
                            (department) => DropdownMenuItem<int?>(
                              value: department.id,
                              child: Text(
                                department.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        validator: (value) =>
                            departmentsEnabled && value == null
                            ? AppLocalizations.of(context).selectDepartmentError
                            : null,
                        onChanged: departmentsEnabled
                            ? (value) {
                                setState(() {
                                  _departmentId = value;
                                  _fieldErrors.remove('department_id');
                                });
                              }
                            : null,
                      ),
                      const SizedBox(height: 26),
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
                                    ? AppLocalizations.of(context).saveChanges
                                    : AppLocalizations.of(context).createUser,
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

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return AppLocalizations.of(context).emailEnter;
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(email)
        ? null
        : AppLocalizations.of(context).emailInvalid;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (!_isEditing && password.isEmpty) {
      return AppLocalizations.of(context).passwordEnter;
    }
    if (password.isNotEmpty && (password.length < 8 || password.length > 128)) {
      return AppLocalizations.of(context).passwordLength;
    }
    return null;
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  bool _isSupportedRole(String role) =>
      const {'admin', 'department_manager', 'employee'}.contains(role);
}
