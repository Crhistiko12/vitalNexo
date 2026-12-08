import '../../../core/constants/app_constants.dart';
import '../model/user_model.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';

/// Implementación temporal de autenticación. Se reemplazará por un
/// repositorio conectado a Dio cuando exista backend real.
class AuthRepositoryMock implements AuthRepository {
  static const UserModel _adminUser = UserModel(
    id: 'usr_admin_001',
    name: 'Valentina Ríos',
    email: AppConstants.demoEmail,
    role: 'admin',
  );

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(AppConstants.mockLoginLatency);

    final String normalizedEmail = email.trim().toLowerCase();
    final bool hasValidCredentials =
        normalizedEmail == AppConstants.demoEmail &&
        password == AppConstants.demoPassword;

    if (!hasValidCredentials) {
      throw const AuthException(AppConstants.invalidCredentials);
    }

    return const AuthResult(user: _adminUser, token: AppConstants.demoToken);
  }

  @override
  Future<UserModel?> restoreSession(String token) async {
    await Future<void>.delayed(AppConstants.mockSessionLatency);
    return token.isEmpty ? null : _adminUser;
  }

  @override
  Future<void> logout() {
    return Future<void>.delayed(AppConstants.mockLogoutLatency);
  }
}
