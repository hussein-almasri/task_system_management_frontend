import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/auth_user.dart';
import '../models/login_response.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );
    return LoginResponse.fromJson(_readObject(response.data, 'login'));
  }

  Future<AuthUser> currentUser() async {
    final response = await _client.get(ApiEndpoints.currentUser);
    return AuthUser.fromJson(_readObject(response.data, 'current user'));
  }

  Future<void> logout() async {
    await _client.post(ApiEndpoints.logout);
  }

  Map<String, dynamic> _readObject(Object? value, String responseName) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw FormatException('The $responseName response has an invalid format.');
  }
}
