import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../data/models/auth/auth_response.dart';

part 'auth_state.freezed.dart';

/// Authentication state for the app
@freezed
class AuthState with _$AuthState {
  /// Initial state - checking authentication
  const factory AuthState.initial() = _Initial;

  /// Loading state - performing auth operation
  const factory AuthState.loading() = _Loading;

  /// Authenticated state - user is logged in
  const factory AuthState.authenticated({
    required UserResponse user,
    required bool onboardingCompleted,
  }) = _Authenticated;

  /// Unauthenticated state - user needs to login
  const factory AuthState.unauthenticated() = _Unauthenticated;

  /// Error state - auth operation failed
  const factory AuthState.error({
    required String message,
    List<String>? fieldErrors,
  }) = _Error;
}

/// Login form state
@freezed
class LoginFormState with _$LoginFormState {
  const factory LoginFormState({
    @Default('') String email,
    @Default('') String password,
    @Default(false) bool isLoading,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) = _LoginFormState;
}

/// Register form state
@freezed
class RegisterFormState with _$RegisterFormState {
  const factory RegisterFormState({
    @Default('') String email,
    @Default('') String username,
    @Default('') String password,
    @Default('') String confirmPassword,
    @Default(false) bool isLoading,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) = _RegisterFormState;
}
