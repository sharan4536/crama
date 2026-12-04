import 'package:flutter/material.dart';

class CramaTypography {
  // Inter is not yet bundled in pubspec.yaml; use platform default until font assets are added.
  static const String? fontFamily = null;

  static const TextStyle headlineXl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    height: 1.1,
    letterSpacing: -1.92, // -0.04em of 48px
    fontWeight: FontWeight.w700,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 1.2,
    letterSpacing: -0.96, // -0.03em of 32px
    fontWeight: FontWeight.w600,
  );

  static const TextStyle headlineLgMobile = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 1.2,
    letterSpacing: -0.48, // -0.02em of 24px
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 1.6,
    letterSpacing: 0.18, // 0.01em of 18px
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.5,
    letterSpacing: 0.32, // 0.02em of 16px
    fontWeight: FontWeight.w400,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.4,
    letterSpacing: 0.6, // 0.05em of 12px
    fontWeight: FontWeight.w500,
  );
}
