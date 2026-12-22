import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import 'task_archive_detail_screen.dart';

class TaskArchiveListScreen extends StatefulWidget {
  const TaskArchiveListScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<TaskArchiveListScreen> createState() => _TaskArchiveListScreenState();
}

class _TaskArchiveListScreenState extends State<TaskArchiveListScreen> {
  final _searchController = TextEditingController();
  List<Archive> _archives = const [];
  String? _statusFilter;
  String? _priorityFilter;
  int? _departmentFilter;
  bool _isLoading = true;
  String? _errorMessage;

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

  bool get _canViewArchives =>
      widget.user.role == AppRole.admin ||
      widget.user.role == AppRole.departmentManager;

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final archives = await widget.repository.getArchives(
        search: _searchController.text.isNotEmpty
            ? _searchController.text
            : null,
        status: _statusFilter,
        priority: _priorityFilter,
        sourceDepartmentId: _departmentFilter,
      );
      if (mounted) {
        setState(() {
          _archives = archives;
          _isLoading = false;
        });
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(
            context,
            exception.message,
            statusCode: exception.statusCode,
          );
          _isLoading = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401) {
      unawaited(widget.onLogout());
    }
  }

  List<Archive> _filterArchives(List<Archive> archives) {
    final query = _searchController.text.trim().toLowerCase();
    return archives.where((archive) {
      final matchesQuery = query.isEmpty ||
          archive.title.toLowerCase().contains(query);
      final matchesStatus = _statusFilter == null || archive.status == _statusFilter;
      final matchesPriority = _priorityFilter == null || archive.priority == _priorityFilter;
      final matchesDepartment =
          _departmentFilter == null || archive.sourceDepartmentId == _departmentFilter;
      return matchesQuery && matchesStatus && matchesPriority && matchesDepartment;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredArchives = _filterArchives(_archives);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.archives),
        actions: [
          if (_canViewArchives)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'refresh') {
                  unawaited(_load());
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'refresh',
                  child: ListTile(
                    leading: Icon(Icons.refresh),
                    title: Text('Refresh'),
                  ),
                ),
              ],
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
                          labelText: l10n.search,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) {
                          // Apply search on change
                        },
                      ),
                      const SizedBox(height: 10),
                      if (_canViewArchives) ...[
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final statusFilter = DropdownButtonFormField<String?>(
                              initialValue: _statusFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.statusLabel,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(l10n.allStatuses),
                                ),
                                ...['pending', 'in_progress', 'on_hold', 'completed',
                                    'cancelled'].map(
                                  (s) => DropdownMenuItem<String?>(
                                    value: s,
                                    child: Text(s),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _statusFilter = value),
                            );
                            final priorityFilter = DropdownButtonFormField<String?>(
                              initialValue: _priorityFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.priorityLabel,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(l10n.allPriorities),
                                ),
                                ...['low', 'medium', 'high', 'urgent'].map(
                                  (p) => DropdownMenuItem<String?>(
                                    value: p,
                                    child: Text(p),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _priorityFilter = value),
                            );
                            final departmentFilter = DropdownButtonFormField<int?>(
                              initialValue: _departmentFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.department,
                              ),
                              items: [
                                DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text(l10n.allDepartments),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _departmentFilter = value),
                            );
                            if (constraints.maxWidth < 430) {
                              return Column(
                                children: [
                                  statusFilter,
                                  const SizedBox(height: 10),
                                  priorityFilter,
                                  const SizedBox(height: 10),
                                  departmentFilter,
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: statusFilter),
                                const SizedBox(width: 10),
                                Expanded(child: priorityFilter),
                                const SizedBox(width: 10),
                                Expanded(child: departmentFilter),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _buildBody(filteredArchives, l10n),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Archive> archives, AppLocalizations l10n) {
    if (_isLoading && _archives.isEmpty) {
      return const AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _archives.isEmpty) {
      return AppErrorState(
        message: errorMessage,
        actionLabel: l10n.tryAgain,
        onRetry: () => unawaited(_load()),
      );
    }
    if (archives.isEmpty) {
      return AppEmptyState(
        title: l10n.emptyArchives,
        icon: Icons.archive_outlined,
        actionLabel: null,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: archives.length,
        itemBuilder: (context, index) {
          final archive = archives[index];
          return _ArchiveListTile(
            archive: archive,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TaskArchiveDetailScreen(
                  archiveId: archive.id,
                  user: widget.user,
                  repository: widget.repository,
                  onLogout: widget.onLogout,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ArchiveListTile extends StatelessWidget {
  const _ArchiveListTile({
    required this.archive,
    required this.onTap,
  });

  final Archive archive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formattedDate = archive.archivedAt != null
        ? intl.DateFormat.yMMMd().format(archive.archivedAt!.toLocal())
        : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.archive_outlined),
        title: Text(archive.title),
        subtitle: Text(
          '${l10n.archiveArchived}: $formattedDate',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}