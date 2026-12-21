import 'package:flutter/material.dart';
import 'crama_colors.dart';
import 'crama_typography.dart';

class CramaTheme {
  static ThemeData get editorialTheme => themeFor(const Locale('en'));

  static ThemeData themeFor(Locale locale) {
    final isIndic = locale.languageCode != 'en';
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(color: CramaColors.outlineVariant),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: CramaTypography.fontFamily,
      colorScheme: const ColorScheme.light(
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
        surface: CramaColors.surface,
        onSurface: CramaColors.onSurface,
        surfaceContainerHighest: CramaColors.surfaceContainerHighest,
        onSurfaceVariant: CramaColors.onSurfaceVariant,
        outline: CramaColors.outline,
        outlineVariant: CramaColors.outlineVariant,
        error: CramaColors.error,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: CramaColors.background,
      textTheme:
          TextTheme(
            displayLarge: isIndic
                ? CramaTypography.headlineXl.copyWith(
                    letterSpacing: 0,
                    height: 1.28,
                  )
                : CramaTypography.headlineXl,
            displayMedium: isIndic
                ? CramaTypography.headlineLg.copyWith(
                    letterSpacing: 0,
                    height: 1.32,
                  )
                : CramaTypography.headlineLg,
            displaySmall: isIndic
                ? CramaTypography.headlineLgMobile.copyWith(
                    letterSpacing: 0,
                    height: 1.32,
                  )
                : CramaTypography.headlineLgMobile,
            headlineMedium: isIndic
                ? CramaTypography.headlineLgMobile.copyWith(
                    letterSpacing: 0,
                    height: 1.32,
                  )
                : CramaTypography.headlineLgMobile,
            bodyLarge: CramaTypography.bodyLg,
            bodyMedium: CramaTypography.bodyMd,
            labelSmall: isIndic
                ? CramaTypography.labelSm.copyWith(letterSpacing: 0)
                : CramaTypography.labelSm,
          ).apply(
            bodyColor: CramaColors.onSurface,
            displayColor: CramaColors.onSurface,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CramaColors.background,
        foregroundColor: CramaColors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: CramaColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: CramaColors.onSurfaceVariant,
        size: 20,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CramaColors.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: CramaColors.primary),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: const TextStyle(color: CramaColors.outline, fontSize: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CramaColors.primary,
          foregroundColor: CramaColors.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CramaColors.onSurface,
          side: const BorderSide(color: CramaColors.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: CramaColors.onSurface,
        contentTextStyle: TextStyle(
          fontFamily: CramaTypography.fontFamily,
          color: CramaColors.surface,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: CramaTypography.fontFamily,
            fontSize: 10,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? CramaColors.primary
                : CramaColors.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? CramaColors.primary
                : CramaColors.onSurfaceVariant,
          ),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 500),
      ),
    );
  }
}
