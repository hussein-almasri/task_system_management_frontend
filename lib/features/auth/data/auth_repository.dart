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
    final token = response['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('The login response did not include an access token.');
    }

    await _tokenStorage.saveToken(token);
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
}
