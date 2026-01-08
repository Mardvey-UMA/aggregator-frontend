import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: ThemeConfig.primaryColor,
        onPrimary: ThemeConfig.onPrimary,
        primaryContainer: ThemeConfig.primaryVariant,
        secondary: ThemeConfig.secondaryColor,
        onSecondary: ThemeConfig.onSecondary,
        secondaryContainer: ThemeConfig.secondaryVariant,
        surface: ThemeConfig.surfaceColor,
        onSurface: ThemeConfig.onSurface,
        error: ThemeConfig.errorColor,
        onError: ThemeConfig.onError,
      ),
      scaffoldBackgroundColor: ThemeConfig.backgroundColor,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: ThemeConfig.surfaceColor,
        foregroundColor: ThemeConfig.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: ThemeConfig.elevationSm,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusMd),
        ),
        color: ThemeConfig.surfaceColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: ThemeConfig.elevationSm,
          padding: const EdgeInsets.symmetric(
            horizontal: ThemeConfig.spacingLg,
            vertical: ThemeConfig.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: ThemeConfig.spacingLg,
            vertical: ThemeConfig.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: ThemeConfig.spacingMd,
            vertical: ThemeConfig.spacingSm,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ThemeConfig.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: const BorderSide(color: ThemeConfig.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: const BorderSide(color: ThemeConfig.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: const BorderSide(color: ThemeConfig.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: const BorderSide(color: ThemeConfig.errorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ThemeConfig.spacingMd,
          vertical: ThemeConfig.spacingMd,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ThemeConfig.dividerColor,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: ThemeConfig.darkPrimaryColor,
        onPrimary: Colors.black,
        secondary: ThemeConfig.secondaryColor,
        onSecondary: Colors.black,
        surface: ThemeConfig.darkSurfaceColor,
        onSurface: ThemeConfig.darkOnSurface,
        error: ThemeConfig.errorColor,
        onError: ThemeConfig.onError,
      ),
      scaffoldBackgroundColor: ThemeConfig.darkBackgroundColor,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: ThemeConfig.darkSurfaceColor,
        foregroundColor: ThemeConfig.darkOnSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: ThemeConfig.elevationSm,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusMd),
        ),
        color: ThemeConfig.darkSurfaceColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: ThemeConfig.elevationSm,
          padding: const EdgeInsets.symmetric(
            horizontal: ThemeConfig.spacingLg,
            vertical: ThemeConfig.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: ThemeConfig.spacingLg,
            vertical: ThemeConfig.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ThemeConfig.darkSurfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
          borderSide: const BorderSide(color: ThemeConfig.darkPrimaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ThemeConfig.spacingMd,
          vertical: ThemeConfig.spacingMd,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
        ),
      ),
    );
  }
}
