import '../../../shared/models/user_profile.dart';

enum AuthStatus { initializing, unauthenticated, authenticated }

/// Immutable authentication state exposed by [AuthController].
class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  });

  const AuthState.initializing()
      : status = AuthStatus.initializing,
        user = null,
        isSubmitting = false,
        errorMessage = null,
        infoMessage = null;

  const AuthState.unauthenticated({
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  })  : status = AuthStatus.unauthenticated,
        user = null;

  const AuthState.authenticated(
    UserProfile profile, {
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  })  : status = AuthStatus.authenticated,
        user = profile;

  final AuthStatus status;
  final UserProfile? user;
  final bool isSubmitting;
  final String? errorMessage;
  final String? infoMessage;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool? isSubmitting,
    String? errorMessage,
    String? infoMessage,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}
