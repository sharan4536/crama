import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'package:crama/shared/widgets/crama_card.dart';

class PricingScreen extends StatelessWidget {
  const PricingScreen({super.key});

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
          vertical: 40.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 64),
                _buildPricingCards(context, isDesktop),
                const SizedBox(height: 64),
                _buildTrustBadges(context),
                const SizedBox(height: 64),
                if (isDesktop) _buildFeatureComparison(context),
                const SizedBox(height: 64),
                Text(
                  'Manage Billing',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.outline,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white24,
                  ),
                ),
                const SizedBox(height: 80), // bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Text(
          'Elevate Your Maison',
          style: Theme.of(
            context,
          ).textTheme.displayLarge?.copyWith(fontSize: 48),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            'Premium intelligence and operational mastery for discerning studios. Choose the foundation that fits your ambition.',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: CramaColors.outline),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildPricingCards(BuildContext context, bool isDesktop) {
    final flex = Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: _buildPricingCard(
            context: context,
            title: 'Atelier Essentials',
            price: '€49',
            description: 'For emerging studios building their foundation.',
            features: ['Core CRM', 'Order Tracking', 'Basic Reporting'],
            buttonLabel: 'Select Essentials',
            isPrimary: false,
            titleColor: CramaColors.primary,
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: Transform.scale(
            scale: isDesktop ? 1.05 : 1.0,
            child: _buildPricingCard(
              context: context,
              title: 'Boutique Intelligence',
              price: '€149',
              description: 'For growing brands demanding AI-driven insights.',
              features: [
                'Everything in Essentials',
                'AI Forecasts',
                'Inventory Intelligence',
                'Advanced Analytics',
              ],
              buttonLabel: 'Upgrade to Intelligence',
              isPrimary: true,
              titleColor: CramaColors.tertiary,
              hasBadge: true,
            ),
          ),
        ),
        SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: _buildPricingCard(
            context: context,
            title: 'Maison Core',
            price: 'Custom',
            description: 'For global luxury houses requiring bespoke scale.',
            features: [
              'Multi-branch Support',
              'Priority AI Training',
              'Custom SLA',
              'Dedicated Concierge',
            ],
            buttonLabel: 'Contact Sales',
            isPrimary: false,
            titleColor: CramaColors.primary,
            isCustomPrice: true,
          ),
        ),
      ],
    );

    if (isDesktop) {
      return IntrinsicHeight(child: flex);
    }
    return flex;
  }

  Widget _buildPricingCard({
    required BuildContext context,
    required String title,
    required String price,
    required String description,
    required List<String> features,
    required String buttonLabel,
    required bool isPrimary,
    required Color titleColor,
    bool isCustomPrice = false,
    bool hasBadge = false,
  }) {
    return CramaCard(
      padding: EdgeInsets.zero,
      hasGlow: isPrimary,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 32,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      price,
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(fontSize: 48),
                    ),
                    if (!isCustomPrice) ...[
                      const SizedBox(width: 4),
                      Text(
                        '/mo',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CramaColors.outline,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CramaColors.outline,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: features
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: CramaColors.tertiary,
                                size: 16,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  f,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: isPrimary
                        ? const LinearGradient(
                            colors: [
                              CramaColors.secondary,
                              CramaColors.surfaceVariant,
                            ],
                          )
                        : null,
                    color: isPrimary
                        ? null
                        : CramaColors.surfaceVariant.withValues(alpha: 0.3),
                    border: isPrimary
                        ? null
                        : Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                  ),
                  child: Center(
                    child: Text(
                      buttonLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isPrimary
                            ? CramaColors.onPrimary
                            : CramaColors.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasBadge)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: CramaColors.tertiary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: Text(
                  'Most Popular',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onTertiary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrustBadges(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 32,
      runSpacing: 16,
      children: [
        _buildBadge(context, Icons.lock_rounded, 'Secure Encryption'),
        _buildBadge(context, Icons.cloud_sync_rounded, 'Cloud Sync'),
      ],
    );
  }

  Widget _buildBadge(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CramaColors.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: CramaColors.tertiary),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: CramaColors.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureComparison(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Text(
            'Feature Comparison',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 32),
          // Header Row
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Features',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: CramaColors.outline),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Essentials',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.outline,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Intelligence',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Maison',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.outline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.white10),
          ),
          // Feature Rows
          _buildFeatureRow(context, 'Client Management', true, true, true),
          _buildFeatureRow(context, 'AI Insights', false, true, true),
          _buildFeatureRow(context, 'Custom API Access', false, false, true),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(
    BuildContext context,
    String feature,
    bool essentials,
    bool intelligence,
    bool maison,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(feature, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(child: Center(child: _buildCheckOrDash(essentials))),
          Expanded(child: Center(child: _buildCheckOrDash(intelligence))),
          Expanded(child: Center(child: _buildCheckOrDash(maison))),
        ],
      ),
    );
  }

  Widget _buildCheckOrDash(bool hasFeature) {
    if (hasFeature) {
      return const Icon(
        Icons.check_rounded,
        color: CramaColors.tertiary,
        size: 16,
      );
    } else {
      return const Text('-', style: TextStyle(color: CramaColors.outline));
    }
  }
}
