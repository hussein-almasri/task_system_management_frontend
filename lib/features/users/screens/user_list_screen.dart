import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../data/user_management_repository.dart';
import '../models/managed_user.dart';
import '../state/user_list_controller.dart';
import 'user_details_screen.dart';
import 'user_form_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({
    super.key,
    required this.admin,
    required this.repository,
    required this.onLogout,
  });

  final AuthUser admin;
  final UserManagementRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late final UserListController _controller;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _roleFilter;
  int? _departmentFilter;
  UserStatus? _statusFilter;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = UserListController(widget.repository)
      ..addListener(_handleState);
    if (widget.admin.role == AppRole.admin) {
      unawaited(_controller.load());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller
      ..removeListener(_handleState)
      ..dispose();
    super.dispose();
  }

  void _handleState() {
    if (_controller.state.sessionExpired && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _openUser(ManagedUser user) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(
          admin: widget.admin,
          userId: user.id,
          repository: widget.repository,
          onLogout: widget.onLogout,
          roles: _controller.state.roles,
          departments: _controller.state.departments,
        ),
      ),
    );
    if (mounted) {
      await _controller.load();
    }
  }

  Future<void> _createUser() async {
    final state = _controller.state;
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UserFormScreen(
          admin: widget.admin,
          repository: widget.repository,
          onLogout: widget.onLogout,
          roles: state.roles,
          departments: state.departments,
        ),
      ),
    );
    if (created == true && mounted) {
      await _controller.load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .fromEnglishSource('User created successfully.'),
            ),
          ),
        );
      }
    }
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _roleFilter = null;
      _departmentFilter = null;
      _statusFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.admin.role != AppRole.admin) {
      return const _AccessDeniedScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).fromEnglishSource('User Management'),
        ),
        actions: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final state = _controller.state;
              return IconButton(
                tooltip: AppLocalizations.of(context)
                    .fromEnglishSource('Create user'),
                onPressed:
                    state.status == UserListStatus.loaded &&
                        state.catalogsLoaded
                    ? _createUser
                    : null,
                icon: const Icon(Icons.person_add_alt_1),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final state = _controller.state;
            if (state.status == UserListStatus.loading) {
              return Center(child: CircularProgressIndicator());
            }
            if (state.status == UserListStatus.error) {
              return _ErrorState(
                message: localizedError(
                  context,
                  state.errorMessage ?? AppLocalizations.of(context).unknownError,
                ),
                onRetry: _controller.load,
              );
            }

            final filteredUsers = filterManagedUsers(
              state.users,
              query: _searchQuery,
              roleId: _roleFilter,
              departmentId: _departmentFilter,
              status: _statusFilter,
            );
            return RefreshIndicator(
              onRefresh: _controller.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            state.users.length == 1
                                ? AppLocalizations.of(context).userCount(state.users.length)
                                : AppLocalizations.of(context).usersCount(state.users.length),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppTheme.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (state.rolesErrorMessage != null ||
                              state.departmentsErrorMessage != null) ...[
                            const SizedBox(height: 12),
                            _CatalogLoadNotice(
                              messages: [
                                if (state.rolesErrorMessage != null)
                                  state.rolesErrorMessage!,
                                if (state.departmentsErrorMessage != null)
                                  state.departmentsErrorMessage!,
                              ],
                              onRetry: _controller.load,
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)
                                  .fromEnglishSource('Search name or email'),
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchQuery.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: AppLocalizations.of(context)
                                          .fromEnglishSource('Clear search'),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(Icons.close),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FilterDropdowns(
                            roles: state.roles,
                            departments: state.departments,
                            roleFilter: _roleFilter,
                            departmentFilter: _departmentFilter,
                            statusFilter: _statusFilter,
                            onRoleChanged: (value) =>
                                setState(() => _roleFilter = value),
                            onDepartmentChanged: (value) =>
                                setState(() => _departmentFilter = value),
                            onStatusChanged: (value) =>
                                setState(() => _statusFilter = value),
                          ),
                          if (_hasFilters) ...[
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton.icon(
                                onPressed: _clearFilters,
                                icon: const Icon(Icons.filter_alt_off),
                                label: Text(
                                  AppLocalizations.of(context)
                                      .fromEnglishSource('Clear filters'),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          if (state.users.isEmpty)
                            _EmptyState(
                              title: AppLocalizations.of(context)
                                  .fromEnglishSource('No users yet'),
                              message: AppLocalizations.of(context)
                                  .fromEnglishSource(
                                    'Create a user to get started.',
                                  ),
                            )
                          else if (filteredUsers.isEmpty)
                            _EmptyState(
                              title: AppLocalizations.of(context)
                                  .fromEnglishSource('No matching users'),
                              message: AppLocalizations.of(context)
                                  .fromEnglishSource(
                                    'Try adjusting your search or filters.',
                                  ),
                            )
                          else
                            ...filteredUsers.map(
                              (user) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _UserTile(
                                  user: user,
                                  onTap: () => _openUser(user),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  bool get _hasFilters =>
      _searchQuery.isNotEmpty ||
      _roleFilter != null ||
      _departmentFilter != null ||
      _statusFilter != null;
}

class _FilterDropdowns extends StatelessWidget {
  const _FilterDropdowns({
    required this.roles,
    required this.departments,
    required this.roleFilter,
    required this.departmentFilter,
    required this.statusFilter,
    required this.onRoleChanged,
    required this.onDepartmentChanged,
    required this.onStatusChanged,
  });

  final List<UserRoleOption> roles;
  final List<UserDepartmentOption> departments;
  final int? roleFilter;
  final int? departmentFilter;
  final UserStatus? statusFilter;
  final ValueChanged<int?> onRoleChanged;
  final ValueChanged<int?> onDepartmentChanged;
  final ValueChanged<UserStatus?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<int?>(
          key: ValueKey('role-$roleFilter'),
          initialValue: roleFilter,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)
                .fromEnglishSource('Filter by role'),
          ),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                AppLocalizations.of(context).fromEnglishSource('All roles'),
              ),
            ),
            ...roles.map(
              (role) => DropdownMenuItem<int?>(
                value: role.id,
              child: Text(AppLocalizations.of(context).roleApiName(role.name)),
              ),
            ),
          ],
          onChanged: onRoleChanged,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int?>(
          key: ValueKey('department-$departmentFilter'),
          initialValue: departmentFilter,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)
                .fromEnglishSource('Filter by department'),
          ),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                AppLocalizations.of(context)
                    .fromEnglishSource('All departments'),
              ),
            ),
            ...departments.map(
              (department) => DropdownMenuItem<int?>(
                value: department.id,
                child: Text(department.name, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: onDepartmentChanged,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<UserStatus?>(
          key: ValueKey('status-$statusFilter'),
          initialValue: statusFilter,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)
                .fromEnglishSource('Filter by status'),
          ),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                AppLocalizations.of(context).fromEnglishSource('All statuses'),
              ),
            ),
            ...UserStatus.values.map(
              (status) => DropdownMenuItem<UserStatus?>(
                value: status,
                child: Text(AppLocalizations.of(context).userStatus(status)),
              ),
            ),
          ],
          onChanged: onStatusChanged,
        ),
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.onTap});

  final ManagedUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = user.status == UserStatus.active;
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF0F7),
          child: Text(
            user.displayName[0].toUpperCase(),
            style: const TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          user.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayEmail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${AppLocalizations.of(context).roleApiName(user.roleName)} · ${user.departmentName ?? AppLocalizations.of(context).noDepartmentOption}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.check_circle : Icons.pause_circle,
              color: isActive ? AppTheme.success : AppTheme.warning,
              size: 19,
            ),
            const SizedBox(height: 3),
            Text(
              AppLocalizations.of(context).userStatus(user.status),
              style: TextStyle(
                color: isActive ? AppTheme.success : AppTheme.warning,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.people_outline, color: AppTheme.navyLight, size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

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
            const Icon(
              Icons.cloud_off_outlined,
              color: AppTheme.navyLight,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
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

class _CatalogLoadNotice extends StatelessWidget {
  const _CatalogLoadNotice({required this.messages, required this.onRetry});

  final List<String> messages;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFF7E8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...messages.map(
              (message) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(message),
              ),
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
      ),
    );
  }
}

class _AccessDeniedScreen extends StatelessWidget {
  const _AccessDeniedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).fromEnglishSource('User Management'),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            AppLocalizations.of(
              context,
            ).fromEnglishSource('You do not have permission to manage users.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
