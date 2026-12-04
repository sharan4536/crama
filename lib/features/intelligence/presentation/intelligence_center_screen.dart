import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class IntelligenceCenterScreen extends StatelessWidget {
  const IntelligenceCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CramaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: CramaColors.onSurfaceVariant,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: 100, // Account for top app bar
              bottom: 120, // Account for bottom bar
              left: 20,
              right: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionHeader(context, 'Today'),
                    const SizedBox(height: 16),
                    _buildNotificationTimelineItem(
                      context: context,
                      type: 'AI Insight',
                      typeColor: CramaColors.tertiary,
                      icon: Icons.auto_awesome_rounded,
                      time: '10m ago',
                      title:
                          'AI Prediction: Midnight Velvet fabric will stock out in 4 days. Reorder recommended.',
                      isFirst: true,
                      hasAction: true,
                    ),
                    _buildNotificationTimelineItem(
                      context: context,
                      type: 'New Commission',
                      typeColor: CramaColors.secondary,
                      icon: Icons.design_services_rounded,
                      time: '2h ago',
                      title:
                          'Eleanor Vance has requested a custom Architectural Gown fitting.',
                      isInteractiveRow: true,
                      rowAvatarUrl:
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuDjdGSJnY5QNuni2QQTKSopRBsX7HATzh8vfWyzj7Sp5h3CTlh2Lis8TOKJPjKFzgjnJn9siryT2icnXT2gZtkE_Xeq1BVoI4qkk8lYcPgC5XxWmFJyIxzMp8SecthTBmehxUThkkN4qSLGbMwlaX5z7KmFEHb_dkOEv65vIQKQ3jrLJye1zSnrqsUcSLZN579GQye0dbGj-ySBljSWpWYUDMczkBsJTPpvgfE8JE_fxnXvEIwtQii6',
                      rowText: 'Eleanor Vance',
                    ),
                    _buildNotificationTimelineItem(
                      context: context,
                      type: 'Upcoming Event',
                      typeColor: CramaColors.primary,
                      icon: Icons.event_rounded,
                      time: 'In 2h',
                      title: 'Final Fitting with Marcus Thorne.',
                      isLocationRow: true,
                      rowText: 'Main Atelier, Studio B',
                      isLastInSection: true,
                    ),
                    const SizedBox(height: 32),
                    _buildSectionHeader(context, 'Yesterday'),
                    const SizedBox(height: 16),
                    _buildNotificationTimelineItem(
                      context: context,
                      type: 'Payment Cleared',
                      typeColor: Colors.greenAccent,
                      icon: Icons.payments_rounded,
                      time: '1d ago',
                      title: '\$2,484.00 cleared for Order #MV-2024-089.',
                      isFirst: true,
                    ),
                    _buildNotificationTimelineItem(
                      context: context,
                      type: 'Material Arrival',
                      typeColor: CramaColors.onTertiaryContainer,
                      icon: Icons.inventory_2_rounded,
                      time: '1d ago',
                      title:
                          '120y of Italian Silk has been logged in the Atelier.',
                      isLastInSection: true,
                      isDimmed: true,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Header Overlay
          _buildHeader(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: CramaColors.surface.withValues(alpha: 0.8),
          border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.grid_view_rounded,
                    color: CramaColors.primary,
                  ),
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
                Text(
                  'INTELLIGENCE CENTER',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 20,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.done_all_rounded,
                  size: 16,
                  color: CramaColors.tertiary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Mark all read',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: CramaColors.onSurfaceVariant,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildNotificationTimelineItem({
    required BuildContext context,
    required String type,
    required Color typeColor,
    required IconData icon,
    required String time,
    required String title,
    bool isFirst = false,
    bool isLastInSection = false,
    bool hasAction = false,
    bool isInteractiveRow = false,
    bool isLocationRow = false,
    String? rowAvatarUrl,
    String? rowText,
    bool isDimmed = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Line
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (!isLastInSection)
                  Positioned(
                    top: 48,
                    bottom: -24,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.1),
                            Colors.white.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Card Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Opacity(
                opacity: isDimmed ? 0.7 : 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: CramaColors.surfaceContainerLowest.withValues(
                      alpha: 0.8,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    boxShadow: hasAction
                        ? [
                            BoxShadow(
                              color: typeColor.withValues(alpha: 0.1),
                              blurRadius: 40,
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    children: [
                      if (hasAction)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  typeColor.withValues(alpha: 0.1),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: CramaColors.surfaceContainerHigh,
                                border: Border.all(
                                  color: typeColor.withValues(alpha: 0.3),
                                ),
                                boxShadow: hasAction
                                    ? [
                                        BoxShadow(
                                          color: typeColor.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 15,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(icon, color: typeColor),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        type.toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: typeColor,
                                              letterSpacing: 1.5,
                                            ),
                                      ),
                                      Text(
                                        time,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color:
                                                  CramaColors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(height: 1.5),
                                  ),
                                  if (hasAction) ...[
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                CramaColors
                                                    .surfaceContainerHigh,
                                                CramaColors
                                                    .surfaceContainerHighest,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.1,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.shopping_cart_rounded,
                                                size: 16,
                                                color: CramaColors.onSurface,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Reorder Now',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.close_rounded,
                                              size: 16,
                                              color:
                                                  CramaColors.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Dismiss',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: CramaColors
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (isInteractiveRow) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        if (rowAvatarUrl != null) ...[
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white.withValues(
                                                  alpha: 0.1,
                                                ),
                                              ),
                                              image: DecorationImage(
                                                image: NetworkImage(
                                                  rowAvatarUrl,
                                                ),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          rowText ?? '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: CramaColors
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 14,
                                          color: CramaColors.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (isLocationRow) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CramaColors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.05,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.location_on_rounded,
                                            size: 16,
                                            color: CramaColors.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            rowText ?? '',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
