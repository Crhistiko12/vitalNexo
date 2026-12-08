import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

/// Acceso al almacenamiento seguro. Solo el token de sesión vive aquí.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readToken() {
    return _storage.read(key: AppConstants.tokenStorageKey);
  }

  Future<void> saveToken(String token) {
    return _storage.write(key: AppConstants.tokenStorageKey, value: token);
  }

  Future<void> deleteToken() {
    return _storage.delete(key: AppConstants.tokenStorageKey);
  }

  Future<bool> hasToken() async {
    final String? token = await readToken();
    return token != null && token.isNotEmpty;
  }
}
