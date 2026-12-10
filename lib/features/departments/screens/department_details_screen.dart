import 'dart:async';

import 'package:material_ui/material_ui.dart';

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
          const SnackBar(content: Text('Department updated successfully.')),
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
        title: const Text('Department details'),
        actions: [
          if (department != null)
            IconButton(
              tooltip: 'Edit department',
              onPressed: _editDepartment,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && department == null
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null && department == null
            ? _DepartmentDetailsError(message: _errorMessage!, onRetry: _load)
            : department == null
            ? const Center(child: Text('Department not found.'))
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
          backgroundColor: const Color(0xFFEAF0F7),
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
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5EAF0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Description',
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
                  label: 'Department ID',
                  value: department.id.toString(),
                ),
                _DepartmentDetailRow(
                  label: 'Created',
                  value: _formatDate(department.createdAt),
                ),
                _DepartmentDetailRow(
                  label: 'Last updated',
                  value: _formatDate(department.updatedAt),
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
            label: const Text('Retry'),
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
      appBar: AppBar(title: const Text('Department details')),
      body: const Center(
        child: Text('You do not have permission to view this department.'),
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) {
    return 'Unavailable';
  }
  final local = date.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
