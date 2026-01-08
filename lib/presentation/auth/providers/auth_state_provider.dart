import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/app_config.dart';
import '../../../core/utils/logger.dart';
import '../../../data/api/api_exceptions.dart';
import '../../../data/models/auth/auth_response.dart';
import '../../../data/models/auth/login_request.dart';
import '../../../data/models/auth/register_request.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../domain/repositories/auth_repository_interface.dart';
import 'auth_state.dart';

/// Provider for auth state
final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthStateNotifier(authRepository);
});

/// Provider to check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.maybeWhen(
    authenticated: (_, __) => true,
    orElse: () => false,
  );
});

/// Provider to get current user
final currentUserProvider = Provider<UserResponse?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.maybeWhen(
    authenticated: (user, _) => user,
    orElse: () => null,
  );
});

/// Provider to check if onboarding is completed
final onboardingCompletedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.maybeWhen(
    authenticated: (_, onboardingCompleted) => onboardingCompleted,
    orElse: () => false,
  );
});

/// Auth state notifier for managing authentication state
class AuthStateNotifier extends StateNotifier<AuthState> {
  final IAuthRepository _authRepository;

  AuthStateNotifier(this._authRepository) : super(const AuthState.initial()) {
    // Check auth status on initialization
    checkAuthStatus();
  }

  /// Check current authentication status
  Future<void> checkAuthStatus() async {
    try {
      AppLogger.info('Checking authentication status');

      final isAuthenticated = await _authRepository.isAuthenticated();

      if (!isAuthenticated) {
        AppLogger.info('User not authenticated, setting unauthenticated state');
        state = const AuthState.unauthenticated();
        AppLogger.info('Auth state set to: ${state}');
        return;
      }

      // Try to get current user
      try {
        final user = await _authRepository.getCurrentUser();
        final onboardingCompleted = AppConfig.isOnboardingCompleted;

        state = AuthState.authenticated(
          user: user,
          onboardingCompleted: onboardingCompleted,
        );

        AppLogger.info('User authenticated: ${user.id}');
      } catch (e) {
        // Token might be expired, try to refresh
        if (await _authRepository.isTokenExpired()) {
          AppLogger.info('Token expired, attempting refresh');
          // The refresh interceptor should handle this automatically
          // If it fails, we'll catch the error
        }
        state = const AuthState.unauthenticated();
      }
    } catch (e, stackTrace) {
      AppLogger.error('Auth status check failed', e, stackTrace);
      state = const AuthState.unauthenticated();
    }
  }

  /// Set authenticated state after successful login/register
  void setAuthenticated(UserResponse user, {bool onboardingCompleted = false}) {
    state = AuthState.authenticated(
      user: user,
      onboardingCompleted: onboardingCompleted,
    );
  }

  /// Set unauthenticated state
  void setUnauthenticated() {
    state = const AuthState.unauthenticated();
  }

  /// Set loading state
  void setLoading() {
    state = const AuthState.loading();
  }

  /// Set error state
  void setError(String message, {List<String>? fieldErrors}) {
    state = AuthState.error(message: message, fieldErrors: fieldErrors);
  }

  /// Update onboarding completed status
  Future<void> setOnboardingCompleted() async {
    await AppConfig.setOnboardingCompleted(true);

    state.maybeWhen(
      authenticated: (user, _) {
        state = AuthState.authenticated(
          user: user,
          onboardingCompleted: true,
        );
      },
      orElse: () {},
    );
  }

  /// Logout user
  Future<void> logout() async {
    try {
      state = const AuthState.loading();
      await _authRepository.logout();
      state = const AuthState.unauthenticated();
      AppLogger.info('User logged out');
    } catch (e, stackTrace) {
      AppLogger.error('Logout failed', e, stackTrace);
      // Still set unauthenticated even if logout fails
      state = const AuthState.unauthenticated();
    }
  }
}

/// Provider for login functionality
final loginProvider =
    StateNotifierProvider<LoginNotifier, LoginFormState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final authStateNotifier = ref.watch(authStateProvider.notifier);
  return LoginNotifier(authRepository, authStateNotifier);
});

/// Login state notifier
class LoginNotifier extends StateNotifier<LoginFormState> {
  final IAuthRepository _authRepository;
  final AuthStateNotifier _authStateNotifier;

  LoginNotifier(this._authRepository, this._authStateNotifier)
      : super(const LoginFormState());

  /// Update email field
  void setEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null, fieldErrors: null);
  }

  /// Update password field
  void setPassword(String password) {
    state = state.copyWith(
        password: password, errorMessage: null, fieldErrors: null);
  }

  /// Perform login
  Future<bool> login() async {
    if (state.isLoading) return false;

    // Validate
    final errors = <String, String>{};
    if (state.email.isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!state.email.contains('@')) {
      errors['email'] = 'Invalid email format';
    }
    if (state.password.isEmpty) {
      errors['password'] = 'Password is required';
    }

    if (errors.isNotEmpty) {
      state = state.copyWith(fieldErrors: errors);
      return false;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _authRepository.login(
        LoginRequest(
          email: state.email,
          password: state.password,
        ),
      );

      final onboardingCompleted = AppConfig.isOnboardingCompleted;
      _authStateNotifier.setAuthenticated(
        response.user,
        onboardingCompleted: onboardingCompleted,
      );

      state = state.copyWith(isLoading: false);
      AppLogger.info('Login successful');
      return true;
    } on UnauthorizedException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    } on BadRequestException catch (e) {
      final fieldErrors = <String, String>{};
      for (final error in e.validationErrors ?? []) {
        fieldErrors[error.field] = error.message;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        fieldErrors: fieldErrors.isNotEmpty ? fieldErrors : null,
      );
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Login failed', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please try again.',
      );
      return false;
    }
  }

  /// Reset form state
  void reset() {
    state = const LoginFormState();
  }
}

/// Provider for registration functionality
final registerProvider =
    StateNotifierProvider<RegisterNotifier, RegisterFormState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final authStateNotifier = ref.watch(authStateProvider.notifier);
  return RegisterNotifier(authRepository, authStateNotifier);
});

/// Register state notifier
class RegisterNotifier extends StateNotifier<RegisterFormState> {
  final IAuthRepository _authRepository;
  final AuthStateNotifier _authStateNotifier;

  RegisterNotifier(this._authRepository, this._authStateNotifier)
      : super(const RegisterFormState());

  /// Update email field
  void setEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null, fieldErrors: null);
  }

  /// Update username field
  void setUsername(String username) {
    state = state.copyWith(
        username: username, errorMessage: null, fieldErrors: null);
  }

  /// Update password field
  void setPassword(String password) {
    state = state.copyWith(
        password: password, errorMessage: null, fieldErrors: null);
  }

  /// Update confirm password field
  void setConfirmPassword(String confirmPassword) {
    state = state.copyWith(
        confirmPassword: confirmPassword, errorMessage: null, fieldErrors: null);
  }

  /// Perform registration
  Future<bool> register() async {
    if (state.isLoading) return false;

    // Validate
    final errors = <String, String>{};

    if (state.email.isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!state.email.contains('@')) {
      errors['email'] = 'Invalid email format';
    }

    if (state.username.isEmpty) {
      errors['username'] = 'Username is required';
    } else if (state.username.length < 3) {
      errors['username'] = 'Username must be at least 3 characters';
    } else if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(state.username)) {
      errors['username'] = 'Username can only contain letters, numbers, and underscores';
    }

    if (state.password.isEmpty) {
      errors['password'] = 'Password is required';
    } else if (state.password.length < 8) {
      errors['password'] = 'Password must be at least 8 characters';
    } else if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(state.password)) {
      errors['password'] = 'Password must contain uppercase, lowercase, and digit';
    }

    if (state.confirmPassword.isEmpty) {
      errors['confirmPassword'] = 'Please confirm your password';
    } else if (state.password != state.confirmPassword) {
      errors['confirmPassword'] = 'Passwords do not match';
    }

    if (errors.isNotEmpty) {
      state = state.copyWith(fieldErrors: errors);
      return false;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _authRepository.register(
        RegisterRequest(
          email: state.email,
          username: state.username,
          password: state.password,
        ),
      );

      // New user, onboarding not completed
      _authStateNotifier.setAuthenticated(
        response.user,
        onboardingCompleted: false,
      );

      state = state.copyWith(isLoading: false);
      AppLogger.info('Registration successful');
      return true;
    } on ConflictException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    } on BadRequestException catch (e) {
      final fieldErrors = <String, String>{};
      for (final error in e.validationErrors ?? []) {
        fieldErrors[error.field] = error.message;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        fieldErrors: fieldErrors.isNotEmpty ? fieldErrors : null,
      );
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Registration failed', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please try again.',
      );
      return false;
    }
  }

  /// Reset form state
  void reset() {
    state = const RegisterFormState();
  }
}
