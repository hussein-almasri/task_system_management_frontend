import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/admin_dashboard_repository.dart';

enum AdminDashboardStatus {
  loading,
  loaded,
  error,
}

class AdminDashboardState {
  const AdminDashboardState({
    required this.status,
    this.departmentCount,
    this.errorMessage,
    this.sessionExpired = false,
  });

  final AdminDashboardStatus status;
  final int? departmentCount;
  final String? errorMessage;
  final bool sessionExpired;
}

class AdminDashboardController extends ChangeNotifier {
  AdminDashboardController(this._repository);

  final AdminDashboardRepository _repository;

  AdminDashboardState _state = const AdminDashboardState(
    status: AdminDashboardStatus.loading,
  );
  AdminDashboardState get state => _state;

  bool _isLoading = false;

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _state = const AdminDashboardState(status: AdminDashboardStatus.loading);
    notifyListeners();

    try {
      final departmentCount = await _repository.fetchDepartmentCount();
      _state = AdminDashboardState(
        status: AdminDashboardStatus.loaded,
        departmentCount: departmentCount,
      );
    } on ApiException catch (exception) {
      _state = AdminDashboardState(
        status: AdminDashboardStatus.error,
        errorMessage: exception.message,
        sessionExpired: exception.statusCode == 401,
      );
    } on AppException catch (exception) {
      _state = AdminDashboardState(
        status: AdminDashboardStatus.error,
        errorMessage: exception.message,
      );
    } on FormatException {
      _state = const AdminDashboardState(
        status: AdminDashboardStatus.error,
        errorMessage: 'The departments response could not be read.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
