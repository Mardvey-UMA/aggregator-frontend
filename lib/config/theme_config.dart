import 'package:flutter/material.dart';

class ThemeConfig {
  // Primary brand colors - Sage/Olive Green from design
  static const Color primaryColor = Color(0xFF5D6B4A);
  static const Color primaryVariant = Color(0xFF4A5639);
  static const Color onPrimary = Colors.white;

  // Secondary colors
  static const Color secondaryColor = Color(0xFF7D8B6A);
  static const Color secondaryVariant = Color(0xFF6A7858);
  static const Color onSecondary = Colors.white;

  // Background colors - Cream/Beige from design
  static const Color backgroundColor = Color(0xFFE8E4D4);
  static const Color surfaceColor = Color(0xFFF5F2E8);
  static const Color errorColor = Color(0xFFB00020);

  // Text colors
  static const Color onBackground = Color(0xFF2D2D2D);
  static const Color onSurface = Color(0xFF2D2D2D);
  static const Color onError = Colors.white;

  // Additional colors
  static const Color dividerColor = Color(0xFFD4D0C4);
  static const Color disabledColor = Color(0xFFBDBDBD);
  static const Color hintColor = Color(0xFF757575);

  // Card colors
  static const Color cardColor = Color(0xFFF0EDE3);

  // Bottom navigation bar color
  static const Color navBarColor = Color(0xFF5D6B4A);

  // Dark theme colors
  static const Color darkPrimaryColor = Color(0xFF8FA876);
  static const Color darkBackgroundColor = Color(0xFF1A1A1A);
  static const Color darkSurfaceColor = Color(0xFF2D2D2D);
  static const Color darkOnBackground = Color(0xFFE6E1E5);
  static const Color darkOnSurface = Color(0xFFE6E1E5);

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // Border radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusCircular = 999.0;

  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationXs = 1.0;
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;
  static const double elevationXl = 16.0;

  // Font sizes
  static const double fontSizeXs = 10.0;
  static const double fontSizeSm = 12.0;
  static const double fontSizeMd = 14.0;
  static const double fontSizeLg = 16.0;
  static const double fontSizeXl = 20.0;
  static const double fontSizeXxl = 24.0;
  static const double fontSizeDisplay = 32.0;

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 450);
}
