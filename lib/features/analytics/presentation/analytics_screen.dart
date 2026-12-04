import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';
import 'widgets/sparkline.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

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
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 48.0 : 20.0,
          vertical: 32.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                const SizedBox(height: 48),
                _buildKPIGrid(context, isDesktop),
                const SizedBox(height: 48),
                _buildBentoGrid(context, isDesktop),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics Overview',
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Real-time intelligence and performance metrics.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildKPIGrid(BuildContext context, bool isDesktop) {
    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      children: [
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: _buildKPICard(
            context,
            icon: Icons.attach_money_rounded,
            iconColor: CramaColors.tertiary,
            trendLabel: '12.4%',
            isTrendUp: true,
            title: 'Total Revenue',
            value: '\$142.5k',
            sparklineColor: CramaColors.tertiary,
            dataPoints: [20, 30, 25, 40, 35, 60, 50, 70],
            hasGlow: true,
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: _buildKPICard(
            context,
            icon: Icons.credit_card_rounded,
            iconColor: CramaColors.outline,
            trendLabel: '3.2%',
            isTrendUp: false,
            title: 'Expenses',
            value: '\$58.2k',
            sparklineColor: CramaColors.outline,
            dataPoints: [40, 35, 30, 45, 40, 55, 50, 60],
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: _buildKPICard(
            context,
            icon: Icons.account_balance_rounded,
            iconColor: CramaColors.tertiary,
            trendLabel: '8.7%',
            isTrendUp: true,
            title: 'Net Profit',
            value: '\$84.3k',
            sparklineColor: CramaColors.tertiary,
            dataPoints: [10, 20, 15, 30, 25, 40, 35, 50],
          ),
        ),
      ],
    );
  }

  Widget _buildKPICard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String trendLabel,
    required bool isTrendUp,
    required String title,
    required String value,
    required Color sparklineColor,
    required List<double> dataPoints,
    bool hasGlow = false,
  }) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      hasGlow: hasGlow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CramaColors.primaryContainer,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(icon, color: iconColor),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isTrendUp
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 14,
                      color: isTrendUp
                          ? CramaColors.tertiary
                          : CramaColors.outlineVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trendLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isTrendUp
                            ? CramaColors.tertiary
                            : CramaColors.outlineVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
            ).textTheme.displayLarge?.copyWith(fontSize: 48),
          ),
          const SizedBox(height: 16),
          SparklineWidget(color: sparklineColor, dataPoints: dataPoints),
        ],
      ),
    );
  }

  Widget _buildBentoGrid(BuildContext context, bool isDesktop) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: _buildRevenueTrendsChart(context)),
          const SizedBox(width: 24),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _buildPopularDesigns(context),
                const SizedBox(height: 24),
                _buildTopCustomers(context),
              ],
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          _buildRevenueTrendsChart(context),
          const SizedBox(height: 24),
          _buildPopularDesigns(context),
          const SizedBox(height: 24),
          _buildTopCustomers(context),
        ],
      );
    }
  }

  Widget _buildRevenueTrendsChart(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue Trends',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 32),
                  ),
                  Text(
                    'Last 6 Months Trajectory',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  'Export Report',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Large main chart placeholder
          SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(
              children: [
                // Axes
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 30,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '150k',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        '100k',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        '50k',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        '0',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 0,
                  bottom: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jan',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        'Feb',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        'Mar',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        'Apr',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        'May',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                      Text(
                        'Jun',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outlineVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 0,
                  top: 0,
                  bottom: 30,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: SparklineWidget(
                        color: CramaColors.tertiary,
                        dataPoints: const [20, 30, 25, 45, 40, 80],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularDesigns(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Performing',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          _buildDesignItem(
            context,
            'Architectural Ballgown',
            '\$42k',
            0.85,
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAbzmcl6wBMB0JyBfvojuh2NwUX5IH75bmsRlZhtKDs1DLr3epk74465dAKr4dhnyKHb2fhWpP-K6_DLTbaCYtfft20wYSCtG--wtPbiXbDC0KNiWWuhFOvN3ZAZvmYfTStdoeBFTnPaWosde_js7dOIYj_GskGoogmh_nXSkPwrkYAB1G5m_RVEzHi0oScmlssxDlLry_IDWP_GTXoHmm0ul265ZPvuiw6g19UxPs-jHgGEtfVE413',
          ),
          const SizedBox(height: 16),
          _buildDesignItem(
            context,
            'Midnight Velvet Suit',
            '\$28k',
            0.60,
            'https://lh3.googleusercontent.com/aida-public/AB6AXuA-BYGxKZ_RMgiZ6inryMM0uI5wFYe9zRTIXkRDqOeef4DaayiC2oAzNveEssxSELIdn1J7vnNzZZmBOtQA25pv-TnHATCXGmpz-WLz8Xtg2o0SHAGhYhkfq7p_p6c3xo8j3YiASzeI7-4g8JVOtCzJgRcwuRD5mmbyt0d4gyzi2sLjLL-nPLrBI5imkrNK1Sl1ZiiGlnYB39ebfmJ5c5W4K3HysMjG5M2BlaX_zYjdcXGmtQIZai82',
          ),
        ],
      ),
    );
  }

  Widget _buildDesignItem(
    BuildContext context,
    String title,
    String revenue,
    double progress,
    String imageUrl,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.transparent,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 4,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: CramaColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: CramaColors.tertiary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            revenue,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCustomers(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'VIP Clientele',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          _buildClientItem(
            context,
            'Eleanor Vance',
            'LTV: \$125k',
            'PLATINUM',
            CramaColors.tertiary,
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDZkIeIbZeTMXAESxAJcXZUZg87a-eb7w0S-odEIVhOr0rMjHyekg-Q5vnw5l22c_3brVC7BDPmZZpvpEICTi_4NNUBwrbLsGrwPNGZJpiBm7U47DSsOlwstPQDNH5p5sMCjLcvV-nKrZZpyJ4LuptJCmMObSzjkZkqetB7oXmnAJXkK6mfyn5v2hiqCUCjoQTxkf8bg9Xaag_ft7_ORI3ptuDmxN04CAKPO9Po4CymCOLD5j3n1Vmr',
          ),
          const SizedBox(height: 16),
          _buildClientItem(
            context,
            'Marcus Thorne',
            'LTV: \$89k',
            'GOLD',
            CramaColors.secondary,
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAUH2P-Gm5qC2TfQf8pocvm6BsR3CgTAhOXMvch8hgmmvn8kbWV7StHTrqBWZD5tdU8E6nPCgsy1HnrcQok8kwo20ULK-2JinE9CCZxc72oif5_QkXIDx8ExC3hkzRFgUV5dE7ZaMkOiFlOlvAPuXiQEDJgbHRn_pfhcldxjAVZW9RakYrkh62ThAlEpsSeRsc40MXcBIjH9RKOeuwV0FxwIT8Ra7Ay-RrrUBcHq-6ChuIqj_7XDSdd',
          ),
        ],
      ),
    );
  }

  Widget _buildClientItem(
    BuildContext context,
    String name,
    String ltv,
    String tier,
    Color tierColor,
    String avatarUrl,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            image: DecorationImage(
              image: NetworkImage(avatarUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                ltv,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.outlineVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: tierColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: tierColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            tier,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: tierColor,
            ),
          ),
        ),
      ],
    );
  }
}
