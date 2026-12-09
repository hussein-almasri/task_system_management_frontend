import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../errors/app_exception.dart';

class TokenStorage {
  TokenStorage(this._storage);

  static const _tokenKey = 'sanctum_access_token';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      throw const StorageException('Secure token storage is currently unavailable.');
    }
  }

  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
    } on PlatformException {
      throw const StorageException('The secure sign-in session could not be saved.');
    }
  }

  Future<void> deleteToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } on PlatformException {
      throw const StorageException('The saved sign-in session could not be cleared.');
    }
  }
}
