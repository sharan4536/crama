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
    this.borderRadius = 10,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: hasGlow ? CramaColors.surfaceContainerLow : CramaColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: const BorderSide(color: CramaColors.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}
