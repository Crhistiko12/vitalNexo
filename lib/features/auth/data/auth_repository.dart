import '../model/user_model.dart';

class AuthResult {
  const AuthResult({required this.user, required this.token});

  final UserModel user;
  final String token;
}

abstract interface class AuthRepository {
  Future<AuthResult> login({required String email, required String password});

  Future<UserModel?> restoreSession(String token);

  Future<void> logout();
}
