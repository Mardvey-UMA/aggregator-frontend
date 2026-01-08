import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/theme_config.dart';
import '../../../router/app_router.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonScaleAnimation;
  double _currentPageValue = 0.0;

  @override
  void initState() {
    super.initState();

    final initialPage = ref.read(onboardingProvider).currentPage;
    _pageController = PageController(initialPage: initialPage);
    _currentPageValue = initialPage.toDouble();

    _pageController.addListener(() {
      setState(() {
        _currentPageValue = _pageController.page ?? 0;
      });
    });

    // Button animation
    _buttonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _buttonAnimationController.dispose();
    super.dispose();
  }

  Future<void> _onNextPressed() async {
    final onboardingState = ref.read(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    if (onboardingState.isLastPage) {
      await notifier.completeOnboarding();
      if (mounted) {
        context.go(AppRoutes.feed);
      }
    } else {
      notifier.nextPage();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _onSkipPressed() async {
    final notifier = ref.read(onboardingProvider.notifier);
    await notifier.skipOnboarding();
    if (mounted) {
      context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(ThemeConfig.spacingMd),
                child: AnimatedOpacity(
                  opacity: onboardingState.isLastPage ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: onboardingState.isLastPage ? null : _onSkipPressed,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: ThemeConfig.hintColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingState.pages.length,
                onPageChanged: (page) {
                  ref.read(onboardingProvider.notifier).setPage(page);
                },
                itemBuilder: (context, index) {
                  // Calculate offset for parallax effect
                  double pageOffset = _currentPageValue - index;
                  return OnboardingPage(
                    data: onboardingState.pages[index],
                    pageOffset: pageOffset,
                  );
                },
              ),
            ),

            // Bottom section with indicators and buttons
            Padding(
              padding: const EdgeInsets.all(ThemeConfig.spacingLg),
              child: Column(
                children: [
                  // Page indicators
                  OnboardingDotIndicator(
                    currentPage: onboardingState.currentPage,
                    pageCount: onboardingState.pages.length,
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: ThemeConfig.spacingXl),

                  // Navigation buttons
                  Row(
                    children: [
                      // Back button (only show if not on first page)
                      AnimatedOpacity(
                        opacity: onboardingState.isFirstPage ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: onboardingState.isFirstPage ? 0 : 48,
                          child: onboardingState.isFirstPage
                              ? const SizedBox.shrink()
                              : IconButton(
                                  onPressed: () {
                                    ref
                                        .read(onboardingProvider.notifier)
                                        .previousPage();
                                    _pageController.previousPage(
                                      duration: const Duration(milliseconds: 400),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                  ),
                                ),
                        ),
                      ),
                      if (!onboardingState.isFirstPage)
                        const SizedBox(width: ThemeConfig.spacingMd),

                      // Next/Get Started button
                      Expanded(
                        child: GestureDetector(
                          onTapDown: (_) => _buttonAnimationController.forward(),
                          onTapUp: (_) => _buttonAnimationController.reverse(),
                          onTapCancel: () => _buttonAnimationController.reverse(),
                          child: ScaleTransition(
                            scale: _buttonScaleAnimation,
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: onboardingState.isCompleting
                                    ? null
                                    : _onNextPressed,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).colorScheme.primary,
                                  foregroundColor:
                                      Theme.of(context).colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      ThemeConfig.radiusMd,
                                    ),
                                  ),
                                  elevation: 2,
                                ),
                                child: onboardingState.isCompleting
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            onboardingState.isLastPage
                                                ? 'Get Started'
                                                : 'Next',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (!onboardingState.isLastPage) ...[
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 20,
                                            ),
                                          ],
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
