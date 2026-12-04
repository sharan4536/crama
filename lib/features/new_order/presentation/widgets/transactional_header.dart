import 'dart:ui';
import 'package:flutter/material.dart';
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
        filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: CramaColors.surface.withValues(alpha: 0.8),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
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
                    title.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                      letterSpacing: 2,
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
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: CramaColors.tertiary.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 10,
                                  ),
                                ]
                              : [],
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
                    'SAVE DRAFT',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      letterSpacing: 1.5,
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
