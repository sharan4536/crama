import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';
import 'crama_card.dart';

class CramaSelectableCard extends StatelessWidget {
  final Widget child;
  final bool isSelected;
  final VoidCallback onTap;

  const CramaSelectableCard({
    super.key,
    required this.child,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CramaCard(
          hasGlow: isSelected,
          onTap: onTap,
          padding: EdgeInsets
              .zero, // Let the child handle padding if needed, or pass it
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isSelected
                  ? CramaColors.tertiary.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isSelected
                    ? CramaColors.tertiary.withValues(alpha: 0.5)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: child,
          ),
        ),

        // Selection Checkmark
        if (isSelected)
          Positioned(
            top: 24,
            right: 24,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: CramaColors.tertiary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: CramaColors.tertiary.withValues(alpha: 0.6),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: CramaColors.tertiaryContainer,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }
}
