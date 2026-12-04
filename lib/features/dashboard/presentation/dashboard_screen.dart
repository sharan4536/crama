import 'package:flutter/material.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/crama_button.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 32.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreeting(context),
          const SizedBox(height: 80),
          _buildRevenueCard(context, isDesktop),
          const SizedBox(height: 80),
          _buildQuickActions(context, isDesktop),
          const SizedBox(height: 80),
          _buildMetricGrid(context, isDesktop),
          const SizedBox(height: 80),
          _buildBentoGrid(context, isDesktop),
          // Extra padding at bottom for mobile nav
          if (!isDesktop) const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: 32, // Adjusted for typical dashboard view
              fontWeight: FontWeight.bold,
            ),
            children: const [
              TextSpan(text: 'Good Morning '),
              TextSpan(
                text: 'Sharan',
                style: TextStyle(color: CramaColors.primary),
              ),
              TextSpan(text: ' 👋'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Here is your boutique intelligence overview for today.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildRevenueCard(BuildContext context, bool isDesktop) {
    return CramaCard(
      hasGlow: true,
      padding: EdgeInsets.zero, // Custom padding handled inside
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 48.0 : 32.0),
        child: Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: isDesktop
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "TODAY'S REVENUE",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 16,
                  children: [
                    Text(
                      '\$24,890',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -2,
                        fontSize: isDesktop ? 72 : 48,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: CramaColors.tertiary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: CramaColors.tertiary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            color: CramaColors.tertiary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '+12.5%',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: CramaColors.tertiary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!isDesktop) const SizedBox(height: 24),
            // Mock Sparkline
            SizedBox(
              width: isDesktop ? 300 : double.infinity,
              height: 100,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          CramaColors.tertiary.withValues(alpha: 0.1),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: CramaColors.tertiary.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildSparkBar(0.2),
                      _buildSparkBar(0.35),
                      _buildSparkBar(0.25),
                      _buildSparkBar(0.5),
                      _buildSparkBar(0.45),
                      _buildSparkBar(0.7),
                      _buildSparkBar(0.9, isLast: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSparkBar(double heightPercentage, {bool isLast = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: FractionallySizedBox(
          heightFactor: heightPercentage,
          child: Container(
            decoration: BoxDecoration(
              color: isLast
                  ? CramaColors.tertiary
                  : CramaColors.tertiary.withValues(alpha: heightPercentage),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              boxShadow: isLast
                  ? [
                      BoxShadow(
                        color: CramaColors.tertiary.withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDesktop) {
    final actions = [
      _buildActionButton(
        context,
        Icons.add_circle_outline_rounded,
        'New Order',
        CramaColors.tertiary,
        () {
          context.go('/orders');
        },
      ),
      _buildActionButton(
        context,
        Icons.inventory_2_outlined,
        'Update Stock',
        CramaColors.onSurfaceVariant,
        () {
          context.go('/inventory');
        },
      ),
      _buildActionButton(
        context,
        Icons.payments_outlined,
        'Invoices',
        CramaColors.onSurfaceVariant,
        () {
          context.push('/billing');
        },
      ),
      _buildActionButton(
        context,
        Icons.support_agent_rounded,
        'Support',
        CramaColors.onSurfaceVariant,
        () {
          context.go('/more');
        },
      ),
    ];

    if (isDesktop) {
      return Wrap(spacing: 16, runSpacing: 16, children: actions);
    } else {
      // Full bleed scroll on mobile
      return Transform.translate(
        offset: const Offset(-20, 0),
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: actions
                  .map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: a,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    Color iconColor,
    VoidCallback onPressed,
  ) {
    return CramaButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      type: CramaButtonType.secondary,
      isPill: true,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    );
  }

  Widget _buildMetricGrid(BuildContext context, bool isDesktop) {
    final cards = [
      _buildMetricCard(
        context,
        Icons.pending_actions_rounded,
        'Live',
        'Pending Orders',
        '42',
      ),
      _buildMetricCard(
        context,
        Icons.local_shipping_rounded,
        'Today',
        'Deliveries',
        '18',
      ),
      _buildMetricCard(
        context,
        Icons.account_balance_wallet_rounded,
        'Action Req.',
        'Pending Payments',
        '\$4,250',
        isAlert: true,
      ),
    ];

    if (isDesktop) {
      return Row(
        children: cards
            .map(
              (c) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: c == cards.last ? 0 : 24),
                  child: c,
                ),
              ),
            )
            .toList(),
      );
    } else {
      return Column(
        children: cards
            .map(
              (c) =>
                  Padding(padding: const EdgeInsets.only(bottom: 16), child: c),
            )
            .toList(),
      );
    }
  }

  Widget _buildMetricCard(
    BuildContext context,
    IconData icon,
    String badge,
    String title,
    String value, {
    bool isAlert = false,
  }) {
    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: CramaColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Icon(icon, color: CramaColors.primary),
              ),
              Row(
                children: [
                  if (isAlert)
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 14,
                      color: CramaColors.error,
                    ),
                  if (isAlert) const SizedBox(width: 4),
                  Text(
                    badge,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isAlert
                          ? CramaColors.error
                          : CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(fontSize: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoGrid(BuildContext context, bool isDesktop) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: _buildChartArea(context)),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: _buildActivityList(context)),
        ],
      );
    } else {
      return Column(
        children: [
          _buildChartArea(context),
          const SizedBox(height: 24),
          _buildActivityList(context),
        ],
      );
    }
  }

  Widget _buildChartArea(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Weekly Performance',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 24),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.more_horiz,
                  color: CramaColors.onSurfaceVariant,
                ),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            height: 300,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  const Color(0xFF010F1F).withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: const Center(
              child: Text(
                'Chart Component Placeholder',
                style: TextStyle(color: CramaColors.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          _buildActivityItem(
            context,
            Icons.check_circle_outline,
            'Order #8924 fulfilled',
            '2 mins ago • Client: A. Mercer',
            CramaColors.tertiary,
          ),
          _buildActivityItem(
            context,
            Icons.inventory_2_outlined,
            'Low stock alert: Velvet Silk',
            '15 mins ago • SKU-992',
            CramaColors.error,
          ),
          _buildActivityItem(
            context,
            Icons.person_add_outlined,
            'New client registered',
            '1 hour ago • Premium Tier',
            CramaColors.primary,
          ),
          _buildActivityItem(
            context,
            Icons.payment_outlined,
            'Invoice #442 paid',
            '3 hours ago • \$1,200',
            CramaColors.tertiary,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CramaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
