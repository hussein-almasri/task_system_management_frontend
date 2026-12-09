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
    this.sessionExpired = false,
  });

  final UserListStatus status;
  final List<ManagedUser> users;
  final List<UserRoleOption> roles;
  final List<UserDepartmentOption> departments;
  final String? errorMessage;
  final bool sessionExpired;
}

class UserListController extends ChangeNotifier {
  UserListController(this._repository);

  final UserManagementRepository _repository;

  UserListState _state = const UserListState(status: UserListStatus.loading);
  UserListState get state => _state;
  bool _isLoading = false;
  bool _catalogsLoaded = false;
  List<UserRoleOption> _roles = const [];
  List<UserDepartmentOption> _departments = const [];

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _state = const UserListState(status: UserListStatus.loading);
    notifyListeners();
    try {
      final usersFuture = _repository.getUsers();
      if (_catalogsLoaded) {
        _state = UserListState(
          status: UserListStatus.loaded,
          users: await usersFuture,
          roles: _roles,
          departments: _departments,
        );
        return;
      }

      final results = await Future.wait<Object>([
        usersFuture,
        _repository.getRoles(),
        _repository.getDepartments(),
      ]);
      final users = results[0] as List<ManagedUser>;
      _roles = results[1] as List<UserRoleOption>;
      _departments = results[2] as List<UserDepartmentOption>;
      _catalogsLoaded = true;
      _state = UserListState(
        status: UserListStatus.loaded,
        users: users,
        roles: _roles,
        departments: _departments,
      );
    } on ApiException catch (exception) {
      _state = UserListState(
        status: UserListStatus.error,
        errorMessage: exception.message,
        sessionExpired: exception.statusCode == 401,
      );
    } on AppException catch (exception) {
      _state = UserListState(
        status: UserListStatus.error,
        errorMessage: exception.message,
      );
    } on FormatException {
      _state = const UserListState(
        status: UserListStatus.error,
        errorMessage: 'User management data could not be read.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
