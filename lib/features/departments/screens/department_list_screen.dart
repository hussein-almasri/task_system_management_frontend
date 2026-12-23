import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../auth/models/auth_user.dart';
import '../data/department_repository.dart';
import '../models/department.dart';
import 'department_details_screen.dart';
import 'department_form_screen.dart';

class DepartmentListScreen extends StatefulWidget {
  const DepartmentListScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final AuthUser user;
  final DepartmentRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<DepartmentListScreen> createState() => _DepartmentListScreenState();
}

class _DepartmentListScreenState extends State<DepartmentListScreen> {
  final _searchController = TextEditingController();
  List<Department> _departments = const [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    if (widget.user.role == AppRole.admin) {
      unawaited(_load());
    } else {
      _isLoading = false;
    }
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
      final departments = await widget.repository.getDepartments();
      if (mounted) {
        setState(() {
          _departments = departments;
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

  Future<void> _openDepartment(Department department) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DepartmentDetailsScreen(
          departmentId: department.id,
          user: widget.user,
          repository: widget.repository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (mounted) {
      await _load();
    }
  }

  Future<void> _createDepartment() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DepartmentFormScreen(
          user: widget.user,
          repository: widget.repository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (created == true && mounted) {
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .fromEnglishSource('Department created successfully.'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteDepartment(Department department) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteDepartment),
        content: Text(
          '${AppLocalizations.of(context).deleteDepartmentConfirm} "${department.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: _isDeleting ? null : () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _deleteDepartment(department);
    }
  }

  Future<void> _deleteDepartment(Department department) async {
    setState(() {
      _isDeleting = true;
    });
    try {
      await widget.repository.deleteDepartment(id: department.id);
      if (mounted) {
        await _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).departmentDeleted,
            ),
          ),
        );
      }
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        unawaited(widget.onLogout());
      }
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
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.role != AppRole.admin) {
      return const _DepartmentAccessDenied();
    }
    final departments = filterDepartments(
      _departments,
      query: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)
              .fromEnglishSource('Department Management'),
        ),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context)
                .fromEnglishSource('Create department'),
            onPressed: _createDepartment,
            icon: const Icon(Icons.add_business_outlined),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)
                .fromEnglishSource('Refresh departments'),
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: _isLoading && _departments.isEmpty
                ? Center(child: CircularProgressIndicator())
                : _errorMessage != null && _departments.isEmpty
                ? _DepartmentError(message: _errorMessage!, onRetry: _load)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                      children: [
                        Text(
                          AppLocalizations.of(context).departmentCount(
                            intl.NumberFormat.decimalPattern(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(_departments.length),
                          ),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(
                              context,
                            ).fromEnglishSource('Search departments by name'),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: AppLocalizations.of(context)
                                        .fromEnglishSource('Clear search'),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_errorMessage != null)
                          _RefreshErrorNotice(
                            message: _errorMessage!,
                            onRetry: _load,
                          ),
                        if (departments.isEmpty)
                          _DepartmentEmptyState(
                            hasQuery: _searchController.text.trim().isNotEmpty,
                          )
                        else
                          ...departments.map(
                            (department) => _DepartmentCard(
                              department: department,
                              onTap: () => _openDepartment(department),
                              onDelete: () => _confirmDeleteDepartment(department),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({
    required this.department,
    required this.onTap,
    required this.onDelete,
  });

  final Department department;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppTheme.informationBackground,
          child: Icon(Icons.apartment_outlined, color: AppTheme.navy),
        ),
        title: Text(
          department.name,
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (department.description != null &&
                department.description!.trim().isNotEmpty)
              Text(
                department.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              '${AppLocalizations.of(context).employeesCountLabel}: ${department.employeesCount}  ·  ${AppLocalizations.of(context).tasksCountLabel}: ${department.tasksCount}',
              style: TextStyle(
                color: AppTheme.mutedText,
                fontSize: 11,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: AppLocalizations.of(context).deleteDepartment,
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline,
                color: AppTheme.error,
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
              color: AppTheme.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartmentEmptyState extends StatelessWidget {
  const _DepartmentEmptyState({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: AppEmptyState(
        title: hasQuery
            ? 'No departments match your search.'
            : 'No departments yet.',
        description: hasQuery
            ? 'Try a different search term.'
            : 'Create a department to organize work.',
        icon: Icons.apartment_outlined,
      ),
    );
  }
}

class _DepartmentError extends StatelessWidget {
  const _DepartmentError({required this.message, required this.onRetry});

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
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(
                AppLocalizations.of(context).fromEnglishSource('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefreshErrorNotice extends StatelessWidget {
  const _RefreshErrorNotice({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.errorBackground,
      child: ListTile(
        title: Text(message),
        trailing: IconButton(
          tooltip: AppLocalizations.of(context).fromEnglishSource('Retry'),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}

class _DepartmentAccessDenied extends StatelessWidget {
  const _DepartmentAccessDenied();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)
              .fromEnglishSource('Department Management'),
        ),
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
}
