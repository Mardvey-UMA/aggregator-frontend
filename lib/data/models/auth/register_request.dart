import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_request.freezed.dart';
part 'register_request.g.dart';

/// Request model for user registration
///
/// POST /auth/register
///
/// Validation Rules:
/// - email: Valid email format, unique, max 255 characters
/// - username: 3-50 characters, alphanumeric and underscores, unique
/// - password: 8-100 characters, must contain uppercase, lowercase, and digit
@freezed
class RegisterRequest with _$RegisterRequest {
  const factory RegisterRequest({
    required String email,
    required String username,
    required String password,
  }) = _RegisterRequest;

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);
}
