import '../../../core/constants/app_constants.dart';
import 'user_model.dart';

enum AuthStatus { idle, loading, success, error }

class AuthState {
  const AuthState({
    this.status = AuthStatus.idle,
    this.user,
    this.errorMessage,
  });

  const AuthState.guest()
    : status = AuthStatus.success,
      user = const UserModel(
        id: AppConstants.guestRole,
        name: AppConstants.guestName,
        email: '',
        role: AppConstants.guestRole,
      ),
      errorMessage = null;

  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.success && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
