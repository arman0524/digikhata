import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Helper class for theme-aware color selection
class ThemeHelper {
  ThemeHelper._();

  /// Get background color based on theme
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBackground
        : AppColors.background;
  }

  /// Get card background color based on theme
  static Color getCardBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkCardBackground
        : AppColors.white;
  }

  /// Get surface/container color based on theme
  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSurface
        : AppColors.surfaceLight;
  }

  /// Get primary text color based on theme
  static Color getTextPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
  }

  /// Get secondary text color based on theme
  static Color getTextSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;
  }

  /// Get hint text color based on theme
  static Color getTextHintColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.textHintDark
        : AppColors.textHint;
  }

  /// Get border color based on theme
  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.borderLight;
  }

  /// Check if dark theme is active
  static bool isDarkTheme(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
}
