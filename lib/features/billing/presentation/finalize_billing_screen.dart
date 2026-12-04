import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';
import '../../../../shared/widgets/crama_button.dart';

class FinalizeBillingScreen extends StatelessWidget {
  const FinalizeBillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Main Scrollable Content
          SingleChildScrollView(
            padding: EdgeInsets.only(
              top: 100, // Header
              bottom: 120, // Bottom Action Bar
              left: isDesktop ? 48.0 : 20.0,
              right: isDesktop ? 48.0 : 20.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Flex(
                  direction: isDesktop ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Details
                    Expanded(
                      flex: isDesktop ? 7 : 0,
                      child: Column(
                        children: [
                          _buildCustomerSummary(context),
                          const SizedBox(height: 24),
                          _buildGarmentSelection(context, isDesktop),
                        ],
                      ),
                    ),

                    SizedBox(
                      width: isDesktop ? 32 : 0,
                      height: isDesktop ? 0 : 24,
                    ),

                    // Right Column: Pricing
                    Expanded(
                      flex: isDesktop ? 5 : 0,
                      child: _buildPricingBreakdown(context),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Top Header
          _buildTopHeader(context),

          // Bottom Action Bar
          _buildBottomActionBar(context),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
          child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: CramaColors.surface.withValues(alpha: 0.8),
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: CramaColors.onSurface,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Finalize Billing',
                      style: Theme.of(
                        context,
                      ).textTheme.displaySmall?.copyWith(fontSize: 24),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: CramaColors.onSurfaceVariant,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerSummary(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDUxofbCmGobpEpGl8axv0PReir9DwVQzgqzX85t0YPnweW5bXSFUGAtxaVFVX-eb_t7N6dzGR5mcVBafERLsD0P8pKyTfmWHNezLpDvUNPhhflCjrw-mSbRYYmvYumkGvukweOWp4SYcNJQaec7MbvosfawyAoI05kA5Z0zES4wCYKWCRRpQzx5vqadyo-9QTMzHA34G0Dr1lMq29d_4Ltjtskg9DKf5hRfaMeb2RfT41LOWA96XDq',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Eleanor Vance',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: CramaColors.tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: CramaColors.tertiary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    'PLATINUM MEMBER',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: CramaColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildGarmentSelection(BuildContext context, bool isDesktop) {
    return CramaCard(
      padding: const EdgeInsets.all(24),
      child: Flex(
        direction: isDesktop ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isDesktop ? 200 : double.infinity,
            height: isDesktop ? 280 : 350,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuD5YZF2H3o6UBppmZN9wxwnYKf1zL2rG66Se8-8fgCyx3C77sNNvFScAlL2aZvyCwXiv9YQExgeQTvsGrJIDIlPdUSntyfF-TtpiQeX1Bs853z7HFS4_tZlzgitq5_BiI_cWBhMMI1JuRaA2An7fv1lTWUrLraMFeFFx7d-KCl0qm7b4FuNpwnBbe-Ewv20zFFtXcNAcq7vO74WKbJEam2uK3xJT1Wzuh0XLrdHUpZNA0konKZhyBV0',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
          Expanded(
            flex: isDesktop ? 1 : 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Architectural Ballgown',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  'Custom commission featuring structural draping and corsetry.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Icon(
                      Icons.texture_rounded,
                      size: 16,
                      color: CramaColors.tertiary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Midnight Velvet',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.layers_rounded,
                      size: 16,
                      color: CramaColors.tertiary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Italian Silk Lining',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingBreakdown(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          _buildPriceRow(context, 'Base Price', '\$3,800.00', isBold: false),
          const SizedBox(height: 16),
          _buildPriceRow(context, 'GST (18%)', '\$684.00', isBold: false),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.white10),
          ),
          _buildPriceRow(context, 'Total', '\$4,484.00', isBold: true),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CramaColors.surfaceContainerLow.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Column(
              children: [
                _buildPriceRow(
                  context,
                  'Advance Paid',
                  '-\$2,000.00',
                  isBold: false,
                  isNegative: true,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white10),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Remaining Balance',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: CramaColors.tertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '\$2,484.00',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: CramaColors.tertiary,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    BuildContext context,
    String label,
    String price, {
    bool isBold = false,
    bool isNegative = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isBold
                ? CramaColors.onSurface
                : CramaColors.onSurfaceVariant,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          price,
          style: isBold
              ? Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 24)
              : Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: isNegative
                      ? CramaColors.onSurfaceVariant
                      : CramaColors.onSurface,
                ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              CramaColors.surface,
              CramaColors.surface.withValues(alpha: 0.9),
              Colors.transparent,
            ],
          ),
        ),
        child: Center(
          child: SizedBox(
            width: 400,
            child: CramaButton(
              label: 'Generate & Send Invoice',
              icon: Icons.send_rounded,
              onPressed: () {},
              type: CramaButtonType.primary,
              isPill: true,
            ),
          ),
        ),
      ),
    );
  }
}
