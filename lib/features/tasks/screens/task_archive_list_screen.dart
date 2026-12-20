import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl' as intl;
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/core/widgets/app_design_components.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'task_archive_detail_screen.dart';

class TaskArchiveListScreen extends StatefulWidget {
  const TaskArchiveListScreen({
    super.key,
    required AuthUser user,
    required TaskManagementRepository repository,
    required Future<void> Function() onLogout,
  })  : _user = user,
        _repository = repository,
        _onLogout = onLogout;

  final AuthUser _user;
  final TaskManagementRepository _repository;
  final Future<void> Function() _onLogout;

  @override
  State<TaskArchiveListScreen> createState() => _TaskArchiveListScreenState();
}

class _TaskArchiveListScreenState extends State<TaskArchiveListScreen> {
  final _searchController = TextEditingController();
  List<Archive> _archives = const [];
  String? _searchQuery;
  String? _statusFilter;
  String? _priorityFilter;
  int? _departmentFilter;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_isInitialized) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final archives = await _repository.getArchives(
        search: _searchQuery,
        status: _statusFilter,
        priority: _priorityFilter,
        sourceDepartmentId: _departmentFilter,
      );
      if (mounted) {
        setState(() {
          _archives = archives;
          _isLoading = false;
          _isInitialized = true;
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
    if (exception.statusCode == 401 && !_isLoading) {
      _isLoading = true;
      unawaited(widget._onLogout());
    }
  }

  List<Archive> _filterArchives(
    List<Archive> archives, {
    String? query,
    String? status,
    String? priority,
    int? departmentId,
  }) {
    return archives.where((archive) {
      final matchesQuery = query == null ||
          query.isEmpty ||
          archive.title.toLowerCase().contains(query.toLowerCase());
      final matchesStatus =
          status == null || archive.status == status;
      final matchesPriority =
          priority == null || archive.priority == priority;
      final matchesDepartment =
          departmentId == null ||
              archive.sourceDepartmentId == departmentId;
      return matchesQuery && matchesStatus && matchesPriority && matchesDepartment;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filteredArchives = _filterArchives(
      _archives,
      query: _searchController.text.isNotEmpty ? _searchController.text : null,
      status: _statusFilter,
      priority: _priorityFilter,
      departmentId: _departmentFilter,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).archives),
        actions: [
          if (canViewArchives(widget._user))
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).search,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: AppLocalizations.of(context).clearSearch,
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
                const SizedBox(height: 8),
                if (canViewArchives(widget._user)) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: _statusFilter,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).status,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(AppLocalizations.of(context).allStatuses),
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
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
        child: DropdownButtonFormField<String?>(
          initialValue: _priorityFilter,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).priority,
          ),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(AppLocalizations.of(context).allPriorities),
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
        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int?>(
                          initialValue: _departmentFilter,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).department,
                          ),
                          items: [
                            DropdownMenuItem<int?>(
                              value: null,
                              child: Text(AppLocalizations.of(context).allDepartments),
                            ),
                            // Could populate with actual departments
                            ...const [7, 8, 9].map(
                              (d) => DropdownMenuItem<int?>(
                                value: d,
                                child: Text('Department $d'),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _departmentFilter = value),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Expanded(
                  child: _buildBody(filteredArchives),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Archive> archives) {
    if (_isLoading && _archives.isEmpty) {
      return AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _archives.isEmpty) {
      return AppErrorState(
        message: errorMessage,
        actionLabel: AppLocalizations.of(context).tryAgain,
        onRetry: () => unawaited(_load()),
      );
    }
    if (archives.isEmpty) {
      return AppEmptyState(
        title: AppLocalizations.of(context).noArchives,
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
            onTap: () =>
                Navigator.of(context).push(
                  MaterialPageRoute<int>(
                    builder: (_) => TaskArchiveDetailScreen(
                      archiveId: archive.id,
                      user: widget._user,
                      repository: widget._repository,
                    ),
                  ),
                ),
            ),
          ),
        ),
      ),
    );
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
      final formattedDate = intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
          .format(archive.archivedAt.toLocal());

      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: const Icon(Icons.archive_outlined),
          title: Text(archive.title),
          subtitle: Text(
            '${AppLocalizations.of(context).archiveArchived}: ${formattedDate}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
    }
  }
}