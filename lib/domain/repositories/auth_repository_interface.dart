import '../../data/models/auth/auth_response.dart';
import '../../data/models/auth/login_request.dart';
import '../../data/models/auth/register_request.dart';

/// Abstract interface for authentication repository
///
/// Defines the contract for authentication operations
abstract class IAuthRepository {
  /// Register a new user
  ///
  /// Returns [AuthResponse] with tokens and user data on success
  /// Throws [ConflictException] if email or username already exists
  /// Throws [BadRequestException] if validation fails
  Future<AuthResponse> register(RegisterRequest request);

  /// Login with email and password
  ///
  /// Returns [AuthResponse] with tokens and user data on success
  /// Throws [UnauthorizedException] if credentials are invalid
  Future<AuthResponse> login(LoginRequest request);

  /// Refresh the access token using refresh token
  ///
  /// Returns [AuthResponse] with new tokens on success
  /// Throws [UnauthorizedException] if refresh token is invalid
  Future<AuthResponse> refreshToken(String refreshToken);

  /// Logout the current user
  ///
  /// Revokes the refresh token on the server
  Future<void> logout();

  /// Get the current user's profile
  ///
  /// Returns [UserResponse] with user data
  /// Throws [UnauthorizedException] if not authenticated
  Future<UserResponse> getCurrentUser();

  /// Update the current user's profile
  ///
  /// Returns updated [UserResponse]
  /// Throws [ConflictException] if email or username already exists
  Future<UserResponse> updateCurrentUser(UpdateUserRequest request);

  /// Delete the current user's account
  ///
  /// Permanently deletes the user account
  Future<void> deleteCurrentUser();

  /// Check if user is currently authenticated
  ///
  /// Returns true if valid tokens are stored
  Future<bool> isAuthenticated();

  /// Check if access token is expired
  ///
  /// Returns true if token needs to be refreshed
  Future<bool> isTokenExpired();

  /// Clear all stored authentication data
  Future<void> clearAuthData();
}
