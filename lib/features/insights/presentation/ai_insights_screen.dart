import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';

class AiInsightsScreen extends StatelessWidget {
  const AiInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
              top: 100, // Account for top app bar
              bottom: 120, // Account for bottom bar
              left: isDesktop ? 48.0 : 20.0,
              right: isDesktop ? 48.0 : 20.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildMorningBriefing(context, isDesktop),
                    const SizedBox(height: 32),
                    _buildInsightsGrid(context, isDesktop),
                    const SizedBox(height: 32),
                    _buildInventoryAlerts(context),
                  ],
                ),
              ),
            ),
          ),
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
                    Icons.bubble_chart_rounded,
                    color: CramaColors.onSurface,
                  ),
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
                Text(
                  'CRAMA',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 24,
                    letterSpacing: 1.5,
                    color: CramaColors.primary,
                  ),
                ),
              ],
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDcWgvd4ZUpTTsoStd7xN6PeBVYSaqoJCyXNODqRD6GItZISHRw5wNgkbqxf_Rj0m0JqTcn8iZTlPTD6DwjtCshJi0NqeX9PJumXiF3Dalqpr8LN9iq_mYk341yN8SaF-Pp6TBxofJjMl8rG1tN4ZNwWs-hasl1KAczmy9XGJY4Sl9XfMnanzUuFk3AbNlFPTQki2nYx-Vd2_pEBAXXdmRampzAtAqnaFcaVtCsFzViUjn4dG8bmG5d',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMorningBriefing(BuildContext context, bool isDesktop) {
    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      children: [
        Expanded(
          flex: isDesktop ? 7 : 0,
          child: CramaCard(
            padding: const EdgeInsets.all(40),
            hasGlow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: CramaColors.tertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'DAILY BRIEFING',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.tertiary,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Good Morning.',
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(fontSize: 48),
                ),
                const SizedBox(height: 16),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(text: 'Today you have '),
                      TextSpan(
                        text: '4 fittings',
                        style: TextStyle(
                          color: CramaColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(text: ' scheduled and a '),
                      TextSpan(
                        text: '12% revenue growth forecast',
                        style: TextStyle(
                          color: CramaColors.tertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(
                        text: ' for the week. Operations are optimal.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: const Text('View Schedule'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    backgroundColor: CramaColors.primary,
                    foregroundColor: CramaColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
        Expanded(
          flex: isDesktop ? 5 : 0,
          child: CramaCard(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '30-DAY FORECAST',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$142,500',
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(fontSize: 48),
                    ),
                    const SizedBox(width: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            color: CramaColors.tertiary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '+12% vs last mo.',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: CramaColors.tertiary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Abstract Sparkline Representation
                SizedBox(
                  height: 96,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              CramaColors.tertiary.withValues(alpha: 0.1),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      CustomPaint(
                        size: const Size(double.infinity, 96),
                        painter: _SimpleSparklinePainter(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsGrid(BuildContext context, bool isDesktop) {
    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: isDesktop ? 2 : 0,
          child: CramaCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Customer Trends',
                      style: Theme.of(
                        context,
                      ).textTheme.displaySmall?.copyWith(fontSize: 24),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: CramaColors.onSurfaceVariant,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CramaColors.surfaceContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CramaColors.tertiary.withValues(alpha: 0.1),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          color: CramaColors.tertiary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Velvet demand is up 20% this week.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Consider promoting the Winter Collection to capitalize on seasonal interest.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildTrendRow(context, 'Silk Shirting', 'Steady', false),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white10),
                ),
                _buildTrendRow(context, 'Bespoke Suiting (Navy)', '+5%', true),
              ],
            ),
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 24 : 0),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: CramaCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_rounded,
                      color: CramaColors.tertiary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Actionable',
                      style: Theme.of(
                        context,
                      ).textTheme.displaySmall?.copyWith(fontSize: 24),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuAg9j7EPZwdj6u1RkGna5vaAQ0NNJy8AT4B5m98OWnHee601T2hWHxVgSTDxQaIJVR9k1dYXcba22vWR5AY05NTXZNAQFlcex-wU6CCcx1qPzletQNW1xzYgky7dVRMR-eW64bv6KLtw7MzCQ9qeFliWFmQBquvAVXsiqkGaUz1x_OxgyNuH_VsWKLvYs5DdVlxy2c9o4N1OJI9NFCpnh1Yts7XJJgdJWcBg9hRurd0D2UBTaeMCvID',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Eleanor Vance',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last visit: 4 months ago',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: CramaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Schedule Fitting',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendRow(
    BuildContext context,
    String label,
    String status,
    bool isPositive,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isPositive
                ? CramaColors.tertiary.withValues(alpha: 0.1)
                : CramaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: isPositive
                  ? CramaColors.tertiary.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            children: [
              if (isPositive) ...[
                const Icon(
                  Icons.arrow_upward_rounded,
                  size: 14,
                  color: CramaColors.tertiary,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                status,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isPositive
                      ? CramaColors.tertiary
                      : CramaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryAlerts(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inventory Alerts',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          Flex(
            direction: isDesktop ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(
                flex: isDesktop ? 1 : 0,
                child: _buildAlertCard(
                  context,
                  'Italian Wool - Charcoal',
                  'Low stock: 12m remaining',
                  'Reorder (Recommended: 50m)',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDSurvhTiTN7uQMBfi090eLfvtswj-QKL3o64ZLqllszWQPRCWPDPL4rQax8DFQqpaiu5jy_0ZEaW1WuqBwR-ANGts9TFp-Z6TM5EuPpRzXxAVSElzICd2ZMY2PiUCqywdWEZPqdW3n_NfR20YvlZNWMXItRH-oYcuLYR0BjfEy567kWQxKCTmaxrMeagnjEPjlFKoKwsi2hkrOkXPte9HTH7VnHEqW48JjoZeGbrSOhBeWjTqtoaZ8',
                ),
              ),
              SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
              Expanded(
                flex: isDesktop ? 1 : 0,
                child: _buildAlertCard(
                  context,
                  'Silk Lining - Burgundy',
                  'Low stock: 5m remaining',
                  'Reorder (Recommended: 20m)',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuC_Qgb_FQfdyx7XzOGKtPfwRQzWGlb1yfPzpmmwXn1EhW4Y3fuetj19h78DTRnn_PuRke7AQ7OYV6YYVfH-xvV3168WMjUKnnPTnILuDDpsyuhkcNuew-ZUCu6EWi0hfuTbcxXso8BeNhkBjmzthAfc-WyxL_2TYTNv-9oTex0RUBG8ecTzBzV5EcdVlwNi5Hw69q46g6_0yL6DB4xqHbmP6AsUimCIb46TIG1P5gE14I7lweIHoh-_',
                ),
              ),
              SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
              Expanded(
                flex: isDesktop ? 1 : 0,
                child: Container(
                  height: 220,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: CramaColors.surfaceContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.inventory_2_rounded,
                        size: 32,
                        color: CramaColors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'View All Inventory',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '6 items need attention',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: CramaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    String title,
    String alert,
    String action,
    String imageUrl,
  ) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          Text(
            alert,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: CramaColors.error),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Center(
              child: Text(
                action,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleSparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
      size.width * 0.1,
      size.height * 0.8,
      size.width * 0.2,
      size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.4,
      size.height * 0.8,
      size.width * 0.6,
      size.height * 0.3,
    );
    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.5,
      size.width,
      size.height * 0.1,
    );

    final Paint paint = Paint()
      ..color = CramaColors.tertiary.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

    // Draw end dot
    final Paint dotPaint = Paint()..color = CramaColors.tertiary;
    canvas.drawCircle(Offset(size.width, size.height * 0.1), 4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
