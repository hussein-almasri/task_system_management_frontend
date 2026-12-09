import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/auth_repository.dart';
import '../models/auth_user.dart';

enum AuthStatus {
  loading,
  authenticated,
  unauthenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isBusy = false,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;
  final bool isBusy;
}

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AuthState _state = const AuthState(status: AuthStatus.loading);
  AuthState get state => _state;

  Future<void> restoreSession() async {
    _state = const AuthState(status: AuthStatus.loading);
    notifyListeners();
    try {
      final user = await _repository.restoreSession();
      _state = AuthState(
        status: user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated,
        user: user,
      );
    } on AppException catch (exception) {
      _state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: exception.message,
      );
    } on FormatException {
      _state = const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'The server returned an invalid user profile. Please sign in again.',
      );
    }
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _state = const AuthState(
      status: AuthStatus.unauthenticated,
      isBusy: true,
    );
    notifyListeners();
    try {
      final user = await _repository.login(email: email, password: password);
      _state = AuthState(status: AuthStatus.authenticated, user: user);
    } on AppException catch (exception) {
      _state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: exception.message,
      );
    } on FormatException {
      _state = const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'The server returned an invalid sign-in response.',
      );
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _state = const AuthState(status: AuthStatus.loading);
    notifyListeners();
    try {
      await _repository.logout();
      _state = const AuthState(status: AuthStatus.unauthenticated);
    } on AppException catch (exception) {
      _state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: exception.message,
      );
    }
    notifyListeners();
  }
}
