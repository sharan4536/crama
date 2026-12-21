import 'package:flutter/material.dart';

class CramaTypography {
  static const String fontFamily = 'DM Sans';
  static const String editorial = 'Cormorant Garamond';
  static const headlineXl = TextStyle(
    fontFamily: editorial,
    fontSize: 48,
    height: 1.08,
    letterSpacing: -1.2,
    fontWeight: FontWeight.w500,
  );
  static const headlineLg = TextStyle(
    fontFamily: editorial,
    fontSize: 36,
    height: 1.15,
    letterSpacing: -0.6,
    fontWeight: FontWeight.w500,
  );
  static const headlineLgMobile = TextStyle(
    fontFamily: editorial,
    fontSize: 27,
    height: 1.2,
    fontWeight: FontWeight.w500,
  );
  static const bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.6,
  );
  static const bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.5,
  );
  static const labelSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 1.4,
    letterSpacing: 1.0,
    fontWeight: FontWeight.w600,
  );
}
