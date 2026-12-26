import '../../../core/errors/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_user.dart';
import 'auth_api.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> restoreSession();

  Future<AuthUser> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<void> sendResetLink({required String email});

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  });
}

class LaravelAuthRepository implements AuthRepository {
  LaravelAuthRepository(this._api, this._tokenStorage);

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      return await _api.currentUser();
    } on ApiException catch (exception) {
      if (exception.statusCode == 401 || exception.statusCode == 403) {
        await _tokenStorage.deleteToken();
        return null;
      }
      rethrow;
    } on FormatException {
      await _tokenStorage.deleteToken();
      rethrow;
    }
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.login(email: email, password: password);
    await _tokenStorage.saveToken(response.token);
    try {
      return await _api.currentUser();
    } on ApiException {
      await _tokenStorage.deleteToken();
      rethrow;
    } on FormatException {
      await _tokenStorage.deleteToken();
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    AppException? logoutFailure;
    try {
      await _api.logout();
    } on AppException catch (exception) {
      logoutFailure = exception;
    }

    await _tokenStorage.deleteToken();
    if (logoutFailure != null) {
      throw logoutFailure;
    }
  }

  @override
  Future<void> sendResetLink({required String email}) async {
    await _api.sendResetLink(email: email);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _api.resetPassword(
      email: email,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
