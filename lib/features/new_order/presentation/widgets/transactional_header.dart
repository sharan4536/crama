import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crama/core/l10n/crama_l10n.dart';
import 'package:crama/core/theme/crama_colors.dart';

class TransactionalHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback? onSaveDraft;

  const TransactionalHeader({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onClose,
    this.onSaveDraft,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: CramaColors.surface.withValues(alpha: 0.8),
            border: Border(
              bottom: BorderSide(color: CramaColors.outlineVariant, width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Back button
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: CramaColors.onSurfaceVariant,
                ),
                onPressed: onBack,
              ),

              // Center: Progress
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.isIndicLocale ? title : title.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                      letterSpacing: context.isIndicLocale ? 0 : 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(totalSteps, (index) {
                      final isActive = index == (currentStep - 1);
                      final isPast = index < (currentStep - 1);

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 32 : 8,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isActive || isPast
                              ? CramaColors.tertiary
                              : CramaColors.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ],
              ),

              // Right: Close or Save
              if (onSaveDraft != null)
                TextButton(
                  onPressed: onSaveDraft,
                  child: Text(
                    context.tr('SAVE DRAFT'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      letterSpacing: context.isIndicLocale ? 0 : 1.5,
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: CramaColors.onSurfaceVariant,
                  ),
                  onPressed: onClose,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
