import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/logger.dart';

/// Provider for OnboardingService
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService();
});

/// Service for managing onboarding completion state
class OnboardingService {
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _onboardingLastPageKey = 'onboarding_last_page';

  /// Check if onboarding has been completed
  Future<bool> isOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_onboardingCompletedKey) ?? false;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to check onboarding status', e, stackTrace);
      return false;
    }
  }

  /// Mark onboarding as completed
  Future<void> setOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingCompletedKey, true);
      AppLogger.info('Onboarding marked as completed');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save onboarding status', e, stackTrace);
    }
  }

  /// Reset onboarding status (for testing)
  Future<void> resetOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_onboardingCompletedKey);
      await prefs.remove(_onboardingLastPageKey);
      AppLogger.info('Onboarding status reset');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to reset onboarding status', e, stackTrace);
    }
  }

  /// Save last viewed page (for resuming)
  Future<void> saveLastPage(int page) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_onboardingLastPageKey, page);
    } catch (e) {
      // Silently fail for this non-critical operation
    }
  }

  /// Get last viewed page
  Future<int> getLastPage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_onboardingLastPageKey) ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
