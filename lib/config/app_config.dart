import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static late SharedPreferences _prefs;

  static const String appName = 'News Feed';
  static const String appVersion = '1.0.0';

  // Feature flags
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool showOnboardingOnFirstLaunch = true;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // Cache
  static const Duration imageCacheDuration = Duration(days: 7);
  static const int maxCacheSize = 100; // MB

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs => _prefs;

  // Onboarding
  static const String onboardingCompletedKey = 'onboarding_completed';

  static bool get isOnboardingCompleted {
    return _prefs.getBool(onboardingCompletedKey) ?? false;
  }

  static Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(onboardingCompletedKey, value);
  }

  // Theme
  static const String themeModeKey = 'theme_mode';

  static int get themeMode {
    return _prefs.getInt(themeModeKey) ?? 0; // 0 = system, 1 = light, 2 = dark
  }

  static Future<void> setThemeMode(int value) async {
    await _prefs.setInt(themeModeKey, value);
  }
}
