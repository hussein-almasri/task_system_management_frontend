import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/user_management_repository.dart';
import '../models/managed_user.dart';

enum UserListStatus { loading, loaded, error }

class UserListState {
  const UserListState({
    required this.status,
    this.users = const [],
    this.roles = const [],
    this.departments = const [],
    this.errorMessage,
    this.rolesErrorMessage,
    this.departmentsErrorMessage,
    this.rolesLoaded = false,
    this.departmentsLoaded = false,
    this.sessionExpired = false,
  });

  final UserListStatus status;
  final List<ManagedUser> users;
  final List<UserRoleOption> roles;
  final List<UserDepartmentOption> departments;
  final String? errorMessage;
  final String? rolesErrorMessage;
  final String? departmentsErrorMessage;
  final bool rolesLoaded;
  final bool departmentsLoaded;
  final bool sessionExpired;

  bool get catalogsLoaded => rolesLoaded && departmentsLoaded;
}

class UserListController extends ChangeNotifier {
  UserListController(this._repository);

  final UserManagementRepository _repository;

  UserListState _state = const UserListState(status: UserListStatus.loading);
  UserListState get state => _state;
  bool _isLoading = false;
  bool _rolesLoaded = false;
  bool _departmentsLoaded = false;
  List<UserRoleOption> _roles = const [];
  List<UserDepartmentOption> _departments = const [];

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _state = UserListState(
      status: UserListStatus.loading,
      roles: _roles,
      departments: _departments,
      rolesLoaded: _rolesLoaded,
      departmentsLoaded: _departmentsLoaded,
    );
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _capture('GET /api/users', _repository.getUsers),
        _rolesLoaded
            ? Future.value(_LoadResult<List<UserRoleOption>>.success(_roles))
            : _capture('GET /api/roles', _repository.getRoles),
        _departmentsLoaded
            ? Future.value(
                _LoadResult<List<UserDepartmentOption>>.success(_departments),
              )
            : _capture('GET /api/departments', _repository.getDepartments),
      ]);

      final usersResult = results[0] as _LoadResult<List<ManagedUser>>;
      final rolesResult = results[1] as _LoadResult<List<UserRoleOption>>;
      final departmentsResult =
          results[2] as _LoadResult<List<UserDepartmentOption>>;

      final usersError = usersResult.error;
      final rolesError = rolesResult.error;
      final departmentsError = departmentsResult.error;

      _rolesLoaded = rolesError == null;
      _departmentsLoaded = departmentsError == null;
      if (_rolesLoaded) {
        _roles = rolesResult.value!;
      }
      if (_departmentsLoaded) {
        _departments = departmentsResult.value!;
      }

      if (usersError == null) {
        _state = UserListState(
          status: UserListStatus.loaded,
          users: usersResult.value!,
          roles: _roles,
          departments: _departments,
          rolesErrorMessage: rolesError == null
              ? null
              : _friendlyMessage('roles', rolesError),
          departmentsErrorMessage: departmentsError == null
              ? null
              : _friendlyMessage('departments', departmentsError),
          rolesLoaded: _rolesLoaded,
          departmentsLoaded: _departmentsLoaded,
          sessionExpired: _hasExpiredSession([
            rolesError,
            departmentsError,
          ]),
        );
      } else {
        _state = UserListState(
          status: UserListStatus.error,
          errorMessage: _friendlyMessage('users', usersError),
          roles: _roles,
          departments: _departments,
          rolesErrorMessage: rolesError == null
              ? null
              : _friendlyMessage('roles', rolesError),
          departmentsErrorMessage: departmentsError == null
              ? null
              : _friendlyMessage('departments', departmentsError),
          rolesLoaded: _rolesLoaded,
          departmentsLoaded: _departmentsLoaded,
          sessionExpired: _hasExpiredSession([
            usersError,
            rolesError,
            departmentsError,
          ]),
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<_LoadResult<T>> _capture<T>(
    String endpoint,
    Future<T> Function() operation,
  ) async {
    try {
      return _LoadResult<T>.success(await operation());
    } on Exception catch (error, stackTrace) {
      if (kDebugMode) {
        final diagnostic = error is ApiException
            ? 'ApiException(statusCode: ${error.statusCode}, message: ${error.message})'
            : error.toString();
        debugPrint(
          'User Management request failed [$endpoint]: $diagnostic\n$stackTrace',
        );
      }
      return _LoadResult<T>.failure(error);
    }
  }

  bool _hasExpiredSession(Iterable<Object?> errors) {
    return errors.any(
      (error) => error is ApiException && error.statusCode == 401,
    );
  }

  String _friendlyMessage(String resource, Object error) {
    if (error is AppException) {
      return error.message;
    }
    final title = switch (resource) {
      'users' => 'Users',
      'roles' => 'Role options',
      'departments' => 'Department options',
      _ => 'User management data',
    };
    if (error is FormatException) {
      return '$title response could not be read.';
    }
    return '$title could not be loaded. Please try again.';
  }
}

class _LoadResult<T> {
  const _LoadResult._({this.value, this.error});

  factory _LoadResult.success(T value) => _LoadResult._(value: value);

  factory _LoadResult.failure(Object error) => _LoadResult._(error: error);

  final T? value;
  final Object? error;
}
