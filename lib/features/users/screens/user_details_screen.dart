import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../data/user_management_repository.dart';
import '../models/managed_user.dart';
import 'user_form_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({
    super.key,
    required this.admin,
    required this.userId,
    required this.repository,
    required this.onLogout,
    required this.roles,
    required this.departments,
  });

  final AuthUser admin;
  final int userId;
  final UserManagementRepository repository;
  final Future<void> Function() onLogout;
  final List<UserRoleOption> roles;
  final List<UserDepartmentOption> departments;

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  ManagedUser? _user;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isSavingStatus = false;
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
      final user = await widget.repository.getUser(widget.userId);
      if (mounted) {
        setState(() => _user = user);
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        _expireSession();
      }
      if (mounted) {
        setState(() => _errorMessage = exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() => _errorMessage = exception.message);
      }
    } on FormatException {
      if (mounted) {
        setState(() => _errorMessage = 'The user details could not be read.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _expireSession() {
    if (_logoutForExpiredSessionStarted) {
      return;
    }
    _logoutForExpiredSessionStarted = true;
    unawaited(widget.onLogout());
  }

  Future<void> _editUser() async {
    final user = _user;
    if (user == null) {
      return;
    }
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UserFormScreen(
          admin: widget.admin,
          repository: widget.repository,
          onLogout: widget.onLogout,
          roles: widget.roles,
          departments: widget.departments,
          user: user,
        ),
      ),
    );
    if (updated == true && mounted) {
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .fromEnglishSource('User updated successfully.'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _changeStatus() async {
    final user = _user;
    if (user == null || _isSavingStatus) {
      return;
    }
    if (user.status == UserStatus.active && user.id == widget.admin.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).userDeactivateSelf),
        ),
      );
      return;
    }

    final newStatus = user.status == UserStatus.active
        ? UserStatus.inactive
        : UserStatus.active;
    if (newStatus == UserStatus.inactive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context).deactivateUserConfirm),
          content: Text(
            '${user.displayName} will no longer be able to access the system.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.of(context).userActionDeactivate),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        return;
      }
    }

    setState(() => _isSavingStatus = true);
    try {
      final updated = await widget.repository.updateStatus(user.id, newStatus);
      if (mounted) {
        setState(() {
          _user = updated;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newStatus == UserStatus.active
                  ? AppLocalizations.of(context).userActivated
                  : AppLocalizations.of(context).userDeactivated,
            ),
          ),
        );
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        _expireSession();
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizedError(context, exception.message, statusCode: exception.statusCode))));
      }
    } on AppException catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizedError(context, exception.message))));
      }
    } on FormatException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).userUpdatedReadError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingStatus = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.admin.role != AppRole.admin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).fromEnglishSource('User details'),
          ),
        ),
        body: Center(
          child: Text(
            AppLocalizations.of(context).fromEnglishSource(
              'You do not have permission to view this user.',
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).fromEnglishSource('User details'),
        ),
        actions: [
          if (_user != null)
            IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Edit user'),
              onPressed: _editUser,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? _DetailsError(message: _errorMessage!, onRetry: _load)
            : _user == null
            ? Center(
                child: Text(
                  AppLocalizations.of(context)
                      .fromEnglishSource('User not found.'),
                ),
              )
            : _buildDetails(_user!),
      ),
    );
  }

  Widget _buildDetails(ManagedUser user) {
    final isSelf = user.id == widget.admin.id;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: AppTheme.informationBackground,
          child: Text(
            user.displayName[0].toUpperCase(),
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.displayName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(user.displayEmail, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        _DetailCard(
          children: [
            _DetailRow(
              label: AppLocalizations.of(context).fromEnglishSource('User ID'),
              value: intl.NumberFormat.decimalPattern(
                Localizations.localeOf(context).toLanguageTag(),
              ).format(user.id),
            ),
            _DetailRow(
              label: AppLocalizations.of(context).fromEnglishSource('Role'),
              value: AppLocalizations.of(context).roleApiName(user.roleName),
            ),
            _DetailRow(
              label: AppLocalizations.of(context)
                  .fromEnglishSource('Department'),
              value: user.departmentName ?? AppLocalizations.of(context).notAssigned,
            ),
            _DetailRow(
              label: AppLocalizations.of(context)
                  .fromEnglishSource('Account status'),
              value: AppLocalizations.of(context).userStatus(user.status),
              valueColor: user.status == UserStatus.active
                  ? AppTheme.success
                  : AppTheme.warning,
            ),
            if (user.createdAt != null)
              _DetailRow(
                label: AppLocalizations.of(context)
                    .fromEnglishSource('Created'),
                value: _formatDate(context, user.createdAt!),
              ),
            if (user.updatedAt != null)
              _DetailRow(
                label: AppLocalizations.of(context)
                    .fromEnglishSource('Last updated'),
                value: _formatDate(context, user.updatedAt!),
              ),
          ],
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: isSelf || _isSavingStatus ? null : _changeStatus,
          icon: _isSavingStatus
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  user.status == UserStatus.active
                      ? Icons.person_off_outlined
                      : Icons.person_outline,
                ),
          label: Text(
            isSelf
                ? AppLocalizations.of(context).accountCannotDeactivate
                : user.status == UserStatus.active
                ? AppLocalizations.of(context).deactivateUser
                : AppLocalizations.of(context).activateUser,
          ),
        ),
      ],
    );
  }

  String _formatDate(BuildContext context, DateTime dateTime) =>
      intl.DateFormat.yMMMd(
        Localizations.localeOf(context).toLanguageTag(),
      ).add_jm().format(dateTime.toLocal());
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(child: Column(children: children));
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.mutedText),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? AppTheme.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.message, required this.onRetry});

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
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(
                AppLocalizations.of(context).fromEnglishSource('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
