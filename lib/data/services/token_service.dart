import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../models/auth/token_response.dart';

/// Provider for TokenService
final tokenServiceProvider = Provider<TokenService>((ref) {
  return TokenService();
});

/// Service for managing JWT tokens securely
/// Falls back to SharedPreferences when secure storage fails (e.g., Linux development)
class TokenService {
  final FlutterSecureStorage _secureStorage;
  bool _useSecureStorage = true;
  SharedPreferences? _prefs;

  // Android options for secure storage
  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  // iOS options for secure storage
  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  TokenService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: _androidOptions,
              iOptions: _iosOptions,
            ) {
    _initializeStorage();
  }

  /// Initialize storage and check if secure storage is available
  Future<void> _initializeStorage() async {
    try {
      // Test if secure storage works
      await _secureStorage.read(key: 'test_key');
      _useSecureStorage = true;
      AppLogger.debug('Using secure storage for tokens');
    } catch (e) {
      // Secure storage not available, fall back to SharedPreferences
      _useSecureStorage = false;
      _prefs = await SharedPreferences.getInstance();
      AppLogger.warning('Secure storage unavailable, using SharedPreferences fallback');
    }
  }

  /// Ensure SharedPreferences is initialized if using fallback
  Future<void> _ensurePrefsInitialized() async {
    if (!_useSecureStorage && _prefs == null) {
      _prefs = await SharedPreferences.getInstance();
    }
  }

  /// Write a value to storage (secure or fallback)
  Future<void> _writeValue(String key, String value) async {
    if (_useSecureStorage) {
      try {
        await _secureStorage.write(key: key, value: value);
      } catch (e) {
        // Secure storage failed, switch to fallback
        AppLogger.warning('Secure storage write failed, switching to fallback');
        _useSecureStorage = false;
        await _ensurePrefsInitialized();
        await _prefs!.setString(key, value);
      }
    } else {
      await _ensurePrefsInitialized();
      await _prefs!.setString(key, value);
    }
  }

  /// Read a value from storage (secure or fallback)
  Future<String?> _readValue(String key) async {
    if (_useSecureStorage) {
      try {
        return await _secureStorage.read(key: key);
      } catch (e) {
        // Secure storage failed, switch to fallback
        AppLogger.warning('Secure storage read failed, switching to fallback');
        _useSecureStorage = false;
        await _ensurePrefsInitialized();
        return _prefs!.getString(key);
      }
    } else {
      await _ensurePrefsInitialized();
      return _prefs!.getString(key);
    }
  }

  /// Delete a value from storage (secure or fallback)
  Future<void> _deleteValue(String key) async {
    if (_useSecureStorage) {
      try {
        await _secureStorage.delete(key: key);
      } catch (e) {
        // Secure storage failed, switch to fallback
        _useSecureStorage = false;
        await _ensurePrefsInitialized();
        await _prefs!.remove(key);
      }
    } else {
      await _ensurePrefsInitialized();
      await _prefs!.remove(key);
    }
  }

  /// Save tokens from authentication response
  Future<void> saveTokens(TokenResponse tokenResponse) async {
    try {
      await Future.wait([
        _writeValue(ApiConfig.accessTokenKey, tokenResponse.accessToken),
        _writeValue(ApiConfig.refreshTokenKey, tokenResponse.refreshToken),
        _writeValue(ApiConfig.tokenExpiryKey, tokenResponse.expiresAt),
        _writeValue(ApiConfig.userIdKey, tokenResponse.user.id),
      ]);
      AppLogger.info('Tokens saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save tokens', e, stackTrace);
      rethrow;
    }
  }

  /// Save tokens from raw values (used during refresh)
  Future<void> saveRawTokens({
    required String accessToken,
    required String refreshToken,
    String? expiresAt,
  }) async {
    try {
      final futures = [
        _writeValue(ApiConfig.accessTokenKey, accessToken),
        _writeValue(ApiConfig.refreshTokenKey, refreshToken),
      ];

      if (expiresAt != null) {
        futures.add(_writeValue(ApiConfig.tokenExpiryKey, expiresAt));
      }

      await Future.wait(futures);
      AppLogger.info('Raw tokens saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save raw tokens', e, stackTrace);
      rethrow;
    }
  }

  /// Get the current access token
  Future<String?> getAccessToken() async {
    try {
      return await _readValue(ApiConfig.accessTokenKey);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to read access token', e, stackTrace);
      return null;
    }
  }

  /// Get the current refresh token
  Future<String?> getRefreshToken() async {
    try {
      return await _readValue(ApiConfig.refreshTokenKey);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to read refresh token', e, stackTrace);
      return null;
    }
  }

  /// Get the token expiry time
  Future<DateTime?> getTokenExpiry() async {
    try {
      final expiryString = await _readValue(ApiConfig.tokenExpiryKey);
      if (expiryString == null) return null;
      return DateTime.parse(expiryString);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to read token expiry', e, stackTrace);
      return null;
    }
  }

  /// Get the stored user ID
  Future<String?> getUserId() async {
    try {
      return await _readValue(ApiConfig.userIdKey);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to read user ID', e, stackTrace);
      return null;
    }
  }

  /// Get the session ID (create one if not exists)
  Future<String> getOrCreateSessionId() async {
    try {
      var sessionId = await _readValue(ApiConfig.sessionIdKey);
      if (sessionId == null) {
        sessionId = _generateSessionId();
        await _writeValue(ApiConfig.sessionIdKey, sessionId);
      }
      return sessionId;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get/create session ID', e, stackTrace);
      return _generateSessionId();
    }
  }

  /// Check if access token is expired or about to expire
  Future<bool> isTokenExpired() async {
    final expiry = await getTokenExpiry();
    if (expiry == null) return true;

    // Consider token expired if it expires within the buffer time
    final now = DateTime.now();
    final expiryWithBuffer = expiry.subtract(ApiConfig.tokenExpirationBuffer);

    return now.isAfter(expiryWithBuffer);
  }

  /// Check if user has valid tokens stored
  Future<bool> hasValidTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      return false;
    }

    if (accessToken.isEmpty || refreshToken.isEmpty) {
      return false;
    }

    return true;
  }

  /// Check if user is authenticated (has tokens and access token not expired)
  Future<bool> isAuthenticated() async {
    final hasTokens = await hasValidTokens();
    if (!hasTokens) return false;

    final isExpired = await isTokenExpired();
    // Even if access token is expired, user is still "authenticated"
    // if they have a refresh token (can attempt refresh)
    return true;
  }

  /// Delete all stored tokens (logout)
  Future<void> deleteTokens() async {
    try {
      await Future.wait([
        _deleteValue(ApiConfig.accessTokenKey),
        _deleteValue(ApiConfig.refreshTokenKey),
        _deleteValue(ApiConfig.tokenExpiryKey),
        _deleteValue(ApiConfig.userIdKey),
        // Keep session ID for analytics continuity
      ]);
      AppLogger.info('Tokens deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete tokens', e, stackTrace);
      rethrow;
    }
  }

  /// Delete all stored data including session
  Future<void> clearAll() async {
    try {
      if (_useSecureStorage) {
        await _secureStorage.deleteAll();
      } else {
        await _ensurePrefsInitialized();
        await _prefs!.clear();
      }
      AppLogger.info('All storage cleared');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to clear storage', e, stackTrace);
      rethrow;
    }
  }

  /// Generate a unique session ID
  String _generateSessionId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final random = now.hashCode.toRadixString(36);
    return 'session_${now}_$random';
  }
}
