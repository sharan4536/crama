import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';

enum CramaButtonType { primary, secondary }

class CramaButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final CramaButtonType type;
  final bool isPill;
  final double? width;
  final EdgeInsetsGeometry padding;

  const CramaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.type = CramaButtonType.primary,
    this.isPill = true,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
  });

  @override
  State<CramaButton> createState() => _CramaButtonState();
}

class _CramaButtonState extends State<CramaButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final double borderRadius = widget.isPill ? 9999.0 : 16.0;

    Widget buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: 20,
            color: widget.type == CramaButtonType.primary
                ? Colors.white
                : CramaColors.onSurface,
          ),
          const SizedBox(width: 12),
        ],
        Text(
          widget.label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: widget.type == CramaButtonType.primary
                ? Colors.white
                : CramaColors.onSurface,
          ),
        ),
      ],
    );

    Widget decoratedButton;

    if (widget.type == CramaButtonType.primary) {
      decoratedButton = Container(
        width: widget.width,
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isHovered
                ? [
                    CramaColors.surfaceTint,
                    const Color(0xFF8C8A8B),
                  ] // Lighter silver-to-charcoal
                : [
                    CramaColors.surfaceTint,
                    const Color(0xFF5F5E5F),
                  ], // Silver to charcoal
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: buttonContent,
      );
    } else {
      // Secondary Ghost Button with inner glow border
      decoratedButton = Container(
        width: widget.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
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
            padding: const EdgeInsets.all(1), // 1px inner glow border
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(borderRadius - 1),
              ),
              child: buttonContent,
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: widget.onPressed, child: decoratedButton),
    );
  }
}
