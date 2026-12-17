import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../data/department_repository.dart';
import '../models/department.dart';
import 'department_form_screen.dart';

class DepartmentDetailsScreen extends StatefulWidget {
  const DepartmentDetailsScreen({
    super.key,
    required this.departmentId,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final int departmentId;
  final AuthUser user;
  final DepartmentRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<DepartmentDetailsScreen> createState() =>
      _DepartmentDetailsScreenState();
}

class _DepartmentDetailsScreenState extends State<DepartmentDetailsScreen> {
  Department? _department;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.user.role == AppRole.admin) {
      unawaited(_load());
    } else {
      _isLoading = false;
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final department = await widget.repository.getDepartment(
        widget.departmentId,
      );
      if (mounted) {
        setState(() {
          _department = department;
          _isLoading = false;
        });
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        unawaited(widget.onLogout());
      }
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

  Future<void> _editDepartment() async {
    final department = _department;
    if (department == null) {
      return;
    }
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DepartmentFormScreen(
          user: widget.user,
          repository: widget.repository,
          onLogout: widget.onLogout,
          department: department,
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
                  .fromEnglishSource('Department updated successfully.'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.role != AppRole.admin) {
      return const _DepartmentDetailsDenied();
    }
    final department = _department;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).fromEnglishSource('Department details'),
        ),
        actions: [
          if (department != null)
            IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Edit department'),
              onPressed: _editDepartment,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && department == null
            ? Center(child: CircularProgressIndicator())
            : _errorMessage != null && department == null
            ? _DepartmentDetailsError(message: _errorMessage!, onRetry: _load)
            : department == null
            ? Center(
                child: Text(
                  AppLocalizations.of(context)
                      .fromEnglishSource('Department not found.'),
                ),
              )
            : _buildDetails(department),
      ),
    );
  }

  Widget _buildDetails(Department department) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: AppTheme.informationBackground,
          child: const Icon(
            Icons.apartment_outlined,
            color: AppTheme.navy,
            size: 32,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          department.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.of(context).fromEnglishSource('Description'),
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  department.description == null ||
                          department.description!.trim().isEmpty
                      ? 'No description provided.'
                      : department.description!,
                ),
                const SizedBox(height: 18),
                _DepartmentDetailRow(
                  label: AppLocalizations.of(context)
                      .fromEnglishSource('Department ID'),
                  value: department.id.toString(),
                ),
                _DepartmentDetailRow(
                  label: AppLocalizations.of(context)
                      .fromEnglishSource('Created'),
                  value: _formatDate(context, department.createdAt),
                ),
                _DepartmentDetailRow(
                  label: AppLocalizations.of(context)
                      .fromEnglishSource('Last updated'),
                  value: _formatDate(context, department.updatedAt),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DepartmentDetailRow extends StatelessWidget {
  const _DepartmentDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 120,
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

class _DepartmentDetailsError extends StatelessWidget {
  const _DepartmentDetailsError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(
              AppLocalizations.of(context).fromEnglishSource('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DepartmentDetailsDenied extends StatelessWidget {
  const _DepartmentDetailsDenied();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).fromEnglishSource('Department details'),
        ),
      ),
      body: Center(
        child: Text(
          AppLocalizations.of(context).fromEnglishSource(
            'You do not have permission to view this department.',
          ),
        ),
      ),
    );
  }
}

String _formatDate(BuildContext context, DateTime? date) {
  if (date == null) return AppLocalizations.of(context).dateUnavailable;
  return intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
      .format(date.toLocal());
}
