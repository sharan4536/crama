import 'package:flutter/material.dart';
import 'crama_colors.dart';
import 'crama_typography.dart';

class CramaTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: CramaColors.primary,
        onPrimary: CramaColors.onPrimary,
        primaryContainer: CramaColors.primaryContainer,
        onPrimaryContainer: CramaColors.onPrimaryContainer,
        secondary: CramaColors.secondary,
        onSecondary: CramaColors.onSecondary,
        secondaryContainer: CramaColors.secondaryContainer,
        onSecondaryContainer: CramaColors.onSecondaryContainer,
        tertiary: CramaColors.tertiary,
        onTertiary: CramaColors.onTertiary,
        tertiaryContainer: CramaColors.tertiaryContainer,
        onTertiaryContainer: CramaColors.onTertiaryContainer,
        error: CramaColors.error,
        onError: CramaColors.onError,
        errorContainer: CramaColors.errorContainer,
        onErrorContainer: CramaColors.onErrorContainer,
        surface: CramaColors.surface,
        onSurface: CramaColors.onSurface,
        surfaceContainerHighest: CramaColors.surfaceVariant, // Map surfaceVariant here
        onSurfaceVariant: CramaColors.onSurfaceVariant,
      ),
      scaffoldBackgroundColor: CramaColors.background,
      textTheme: const TextTheme(
        displayLarge: CramaTypography.headlineXl,
        displayMedium: CramaTypography.headlineLg,
        displaySmall: CramaTypography.headlineLgMobile,
        bodyLarge: CramaTypography.bodyLg,
        bodyMedium: CramaTypography.bodyMd,
        labelSmall: CramaTypography.labelSm,
      ),
    );
  }
}
