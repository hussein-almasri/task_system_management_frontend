import '../../../core/network/api_client.dart';
import '../models/auth_user.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      'login',
      data: {
        'email': email,
        'password': password,
      },
    );
    return _readObject(response.data, 'login');
  }

  Future<AuthUser> currentUser() async {
    final response = await _client.get('me');
    return AuthUser.fromJson(_readObject(response.data, 'current user'));
  }

  Future<void> logout() async {
    await _client.post('logout');
  }

  Map<String, dynamic> _readObject(Object? value, String responseName) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw FormatException('The $responseName response has an invalid format.');
  }
}
