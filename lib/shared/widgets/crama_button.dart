import 'package:flutter/material.dart';

enum CramaButtonType { primary, secondary }

class CramaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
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
    this.isPill = false,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  });
  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) Icon(icon, size: 18),
        if (icon != null && label.isNotEmpty) const SizedBox(width: 9),
        if (label.isNotEmpty)
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
    final style = ButtonStyle(
      padding: WidgetStatePropertyAll(padding),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isPill ? 24 : 6),
        ),
      ),
    );
    return SizedBox(
      width: width,
      child: type == CramaButtonType.primary
          ? FilledButton(style: style, onPressed: onPressed, child: content)
          : OutlinedButton(style: style, onPressed: onPressed, child: content),
    );
  }
}
