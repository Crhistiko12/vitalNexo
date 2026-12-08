import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/auth_exception.dart';
import '../data/auth_repository.dart';
import '../model/auth_state.dart';
import '../model/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository, this._secureStorage);

  final AuthRepository _repository;
  final SecureStorageService _secureStorage;

  AuthState _state = const AuthState();
  String _email = '';
  String _password = '';
  bool _obscurePassword = true;
  bool _hasSession = false;
  bool _sessionRestored = false;

  AuthState get state => _state;
  AuthStatus get status => _state.status;
  UserModel? get user => _state.user;
  String? get errorMessage => _state.errorMessage;
  String get email => _email;
  bool get obscurePassword => _obscurePassword;
  bool get isLoading => _state.status == AuthStatus.loading;
  bool get hasSession => _hasSession;
  bool get sessionRestored => _sessionRestored;
  bool get isGuest => _state.user?.role == AppConstants.guestRole;

  void onEmailChanged(String value) {
    _email = value;
    _clearErrorIfNeeded();
  }

  void onPasswordChanged(String value) {
    _password = value;
    _clearErrorIfNeeded();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<bool> login() async {
    if (isLoading) {
      return false;
    }

    _state = _state.copyWith(status: AuthStatus.loading, clearError: true);
    notifyListeners();

    try {
      final AuthResult result = await _repository.login(
        email: _email,
        password: _password,
      );
      await _secureStorage.saveToken(result.token);
      _hasSession = true;
      _state = AuthState(status: AuthStatus.success, user: result.user);
      notifyListeners();
      return true;
    } on AuthException catch (exception) {
      _state = AuthState(
        status: AuthStatus.error,
        errorMessage: exception.message,
      );
    } catch (_) {
      _state = const AuthState(
        status: AuthStatus.error,
        errorMessage: AppConstants.unexpectedError,
      );
    }

    notifyListeners();
    return false;
  }

  /// Restaura la sesión desde el token seguro. Devuelve si hay sesión activa.
  Future<bool> restoreSession() async {
    try {
      final String? token = await _secureStorage.readToken();

      if (token == null || token.isEmpty) {
        return _finishRestore(hasSession: false);
      }

      final UserModel? restoredUser = await _repository.restoreSession(token);

      if (restoredUser == null) {
        await _secureStorage.deleteToken();
        return _finishRestore(hasSession: false);
      }

      _hasSession = true;
      _state = AuthState(status: AuthStatus.success, user: restoredUser);
      _sessionRestored = true;
      notifyListeners();
      return true;
    } catch (_) {
      return _finishRestore(hasSession: false);
    }
  }

  bool _finishRestore({required bool hasSession}) {
    _hasSession = hasSession;
    _sessionRestored = true;
    notifyListeners();
    return hasSession;
  }

  void continueAsGuest() {
    _hasSession = true;
    _state = const AuthState.guest();
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } finally {
      await _secureStorage.deleteToken();
      _hasSession = false;
      _email = '';
      _password = '';
      _obscurePassword = true;
      _state = const AuthState();
      notifyListeners();
    }
  }

  void _clearErrorIfNeeded() {
    if (_state.status == AuthStatus.error) {
      _state = _state.copyWith(status: AuthStatus.idle, clearError: true);
      notifyListeners();
    }
  }
}
