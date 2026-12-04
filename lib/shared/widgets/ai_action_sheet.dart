import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/crama_colors.dart';

class AIActionSheet extends StatelessWidget {
  const AIActionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          padding: const EdgeInsets.only(
            top: 12,
            left: 24,
            right: 24,
            bottom: 48,
          ),
          decoration: BoxDecoration(
            color: CramaColors.surfaceContainerLowest.withValues(alpha: 0.85),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 32),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: CramaColors.tertiary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'CRAMA Intelligence',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Action Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                mainAxisSpacing: 24,
                crossAxisSpacing: 16,
                childAspectRatio: 0.8,
                children: [
                  _buildAction(
                    context,
                    Icons.add_circle_outline_rounded,
                    'Create Order',
                    () {},
                  ),
                  _buildAction(
                    context,
                    Icons.receipt_long_rounded,
                    'Generate Invoice',
                    () {},
                  ),
                  _buildAction(
                    context,
                    Icons.mic_rounded,
                    'Voice Billing',
                    () {},
                  ),
                  _buildAction(
                    context,
                    Icons.document_scanner_rounded,
                    'Scan Bill',
                    () {},
                  ),

                  _buildAction(
                    context,
                    Icons.center_focus_strong_rounded,
                    'Scan Design',
                    () {},
                  ),
                  _buildAction(
                    context,
                    Icons.person_add_rounded,
                    'Add Customer',
                    () {},
                  ),
                  _buildAction(
                    context,
                    Icons.chat_bubble_outline_rounded,
                    'Ask AI',
                    () {
                      Navigator.of(context).pop();
                      context.push('/ai');
                    },
                  ),
                  _buildAction(
                    context,
                    Icons.request_quote_rounded,
                    'Quick Quote',
                    () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAction(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0A0A0B).withValues(alpha: 0.6),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: CramaColors.onSurface, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

void showAIActionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const AIActionSheet(),
  );
}
