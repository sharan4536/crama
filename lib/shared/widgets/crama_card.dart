import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';

class CramaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool hasGlow;
  final VoidCallback? onTap;
  final double borderRadius;

  const CramaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.hasGlow = false,
    this.onTap,
    this.borderRadius =
        32.0, // Default to 32px for large cards per new design system
  });

  @override
  Widget build(BuildContext context) {
    // We use an outer container with a gradient padding to create the 1px inner-glow border.
    Widget cardContent = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: hasGlow
            ? [
                BoxShadow(
                  color: CramaColors.aiGlow.withValues(
                    alpha: 0.15,
                  ), // Ethereal glow
                  blurRadius: 48,
                  spreadRadius: 8,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 48,
                  offset: const Offset(0, 24),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
          child: Container(
            // The gradient border wrapper
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.15),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            padding: const EdgeInsets.all(1), // 1px border width
            child: Container(
              // The inner card
              padding: padding,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(borderRadius - 1),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: cardContent),
      );
    }

    return cardContent;
  }
}
