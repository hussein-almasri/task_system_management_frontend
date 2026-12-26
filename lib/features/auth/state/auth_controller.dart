import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/auth_repository.dart';
import '../models/auth_user.dart';

enum AuthStatus {
  loading,
  authenticated,
  unauthenticated,
}

enum ResetPasswordStatus {
  idle,
  sending,
  sent,
  resetting,
  reset,
  error,
}

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isBusy = false,
    this.resetPasswordStatus = ResetPasswordStatus.idle,
    this.resetPasswordErrorMessage,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;
  final bool isBusy;
  final ResetPasswordStatus resetPasswordStatus;
  final String? resetPasswordErrorMessage;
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

  /// Request a password reset link for the given email.
  Future<void> sendResetLink({required String email}) async {
    _state = _state.copyWith(
      resetPasswordStatus: ResetPasswordStatus.sending,
      resetPasswordErrorMessage: null,
    );
    notifyListeners();
    try {
      await _repository.sendResetLink(email: email);
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.sent,
      );
    } on AppException catch (exception) {
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.error,
        resetPasswordErrorMessage: exception.message,
      );
    } on FormatException {
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.error,
        resetPasswordErrorMessage: 'The server returned an invalid response.',
      );
    }
    notifyListeners();
  }

  /// Reset the password using a token, email, and new password.
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    _state = _state.copyWith(
      resetPasswordStatus: ResetPasswordStatus.resetting,
      resetPasswordErrorMessage: null,
    );
    notifyListeners();
    try {
      await _repository.resetPassword(
        email: email,
        token: token,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.reset,
      );
    } on AppException catch (exception) {
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.error,
        resetPasswordErrorMessage: exception.message,
      );
    } on FormatException {
      _state = _state.copyWith(
        resetPasswordStatus: ResetPasswordStatus.error,
        resetPasswordErrorMessage: 'The server returned an invalid response.',
      );
    }
    notifyListeners();
  }

  /// Clear the reset password state and error.
  void clearResetPasswordState() {
    _state = _state.copyWith(
      resetPasswordStatus: ResetPasswordStatus.idle,
      resetPasswordErrorMessage: null,
    );
    notifyListeners();
  }
}

extension _AuthStateCopyWith on AuthState {
  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? errorMessage,
    bool? isBusy,
    ResetPasswordStatus? resetPasswordStatus,
    String? resetPasswordErrorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isBusy: isBusy ?? this.isBusy,
      resetPasswordStatus: resetPasswordStatus ?? this.resetPasswordStatus,
      resetPasswordErrorMessage:
          resetPasswordErrorMessage ?? this.resetPasswordErrorMessage,
    );
  }
}
