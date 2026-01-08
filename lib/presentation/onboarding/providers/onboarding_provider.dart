import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/onboarding_service.dart';
import '../../auth/providers/auth_state_provider.dart';

/// Onboarding page data model
class OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
  });
}

/// Onboarding state
class OnboardingState {
  final int currentPage;
  final bool isCompleting;
  final List<OnboardingPageData> pages;

  const OnboardingState({
    this.currentPage = 0,
    this.isCompleting = false,
    required this.pages,
  });

  bool get isLastPage => currentPage == pages.length - 1;
  bool get isFirstPage => currentPage == 0;

  OnboardingState copyWith({
    int? currentPage,
    bool? isCompleting,
    List<OnboardingPageData>? pages,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      isCompleting: isCompleting ?? this.isCompleting,
      pages: pages ?? this.pages,
    );
  }
}

/// Provider for onboarding state
final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  final onboardingService = ref.watch(onboardingServiceProvider);
  final authStateNotifier = ref.watch(authStateProvider.notifier);
  return OnboardingNotifier(onboardingService, authStateNotifier);
});

/// Onboarding state notifier
class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final OnboardingService _onboardingService;
  final AuthStateNotifier _authStateNotifier;

  OnboardingNotifier(this._onboardingService, this._authStateNotifier)
      : super(OnboardingState(
          pages: const [
            OnboardingPageData(
              title: 'Discover News That Matters',
              description:
                  'Stay informed with curated news from trusted sources around the world. Your personalized news feed starts here.',
              icon: Icons.explore_outlined,
              iconColor: Color(0xFF5D6B4A),
            ),
            OnboardingPageData(
              title: 'Your Feed, Your Way',
              description:
                  'Customize your experience by selecting topics you care about. We\'ll deliver content tailored just for you.',
              icon: Icons.tune_outlined,
              iconColor: Color(0xFF6B8E23),
            ),
            OnboardingPageData(
              title: 'Real-time Updates',
              description:
                  'Never miss breaking news. Get instant notifications for stories that matter to you most.',
              icon: Icons.notifications_active_outlined,
              iconColor: Color(0xFF8FBC8F),
            ),
          ],
        )) {
    _loadLastPage();
  }

  /// Load last viewed page
  Future<void> _loadLastPage() async {
    final lastPage = await _onboardingService.getLastPage();
    if (lastPage > 0 && lastPage < state.pages.length) {
      state = state.copyWith(currentPage: lastPage);
    }
  }

  /// Go to next page
  void nextPage() {
    if (!state.isLastPage) {
      final newPage = state.currentPage + 1;
      state = state.copyWith(currentPage: newPage);
      _onboardingService.saveLastPage(newPage);
    }
  }

  /// Go to previous page
  void previousPage() {
    if (!state.isFirstPage) {
      final newPage = state.currentPage - 1;
      state = state.copyWith(currentPage: newPage);
      _onboardingService.saveLastPage(newPage);
    }
  }

  /// Set current page (from page view)
  void setPage(int page) {
    if (page >= 0 && page < state.pages.length) {
      state = state.copyWith(currentPage: page);
      _onboardingService.saveLastPage(page);
    }
  }

  /// Complete onboarding and navigate to feed
  Future<void> completeOnboarding() async {
    state = state.copyWith(isCompleting: true);

    await _onboardingService.setOnboardingCompleted();
    await _authStateNotifier.setOnboardingCompleted();

    state = state.copyWith(isCompleting: false);
  }

  /// Skip onboarding
  Future<void> skipOnboarding() async {
    await completeOnboarding();
  }
}
