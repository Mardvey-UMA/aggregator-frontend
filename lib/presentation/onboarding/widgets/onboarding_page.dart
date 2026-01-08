import 'package:flutter/material.dart';

import '../../../config/theme_config.dart';
import '../providers/onboarding_provider.dart';

/// A single onboarding page with animated content
class OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;
  final double pageOffset;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.pageOffset,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate animation values based on page offset
    final scale = (1 - (pageOffset.abs() * 0.3)).clamp(0.7, 1.0);
    final opacity = (1 - (pageOffset.abs() * 0.5)).clamp(0.0, 1.0);
    final translateY = pageOffset.abs() * 50;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ThemeConfig.spacingLg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated icon container
          Transform.scale(
            scale: scale,
            child: Transform.translate(
              offset: Offset(0, -translateY),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: data.iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: data.iconColor.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 80,
                    color: data.iconColor,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ThemeConfig.spacingXxl),
          // Animated title
          Transform.translate(
            offset: Offset(pageOffset * 100, 0),
            child: Opacity(
              opacity: opacity,
              child: Text(
                data.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: ThemeConfig.spacingMd),
          // Animated description
          Transform.translate(
            offset: Offset(pageOffset * 150, 0),
            child: Opacity(
              opacity: opacity,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ThemeConfig.spacingMd,
                ),
                child: Text(
                  data.description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: ThemeConfig.hintColor,
                        height: 1.5,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated dot indicator for onboarding pages
class OnboardingDotIndicator extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final Color activeColor;
  final Color inactiveColor;

  const OnboardingDotIndicator({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.activeColor,
    this.inactiveColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        pageCount,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: currentPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: currentPage == index ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
