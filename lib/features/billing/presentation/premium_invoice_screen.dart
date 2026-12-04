import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class PremiumInvoiceScreen extends StatelessWidget {
  const PremiumInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Ambient Glow Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.3,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.5,
                    colors: [Color(0xFF0D1C2D), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 32),
                      _buildWalletCard(context),
                      const SizedBox(height: 24),
                      _buildActionsGrid(context),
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

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: CramaColors.tertiary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: CramaColors.tertiary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: CramaColors.tertiary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: CramaColors.tertiary.withValues(alpha: 0.8),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'AWAITING PAYMENT',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Total Due',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '\$',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                fontSize: 32,
              ),
            ),
            Text(
              '2,484.00',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 64,
                letterSpacing: -2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Due by Oct 24, 2024',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildWalletCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative Cutouts
          Positioned(
            left: -16,
            bottom: 120, // aligns with the dotted line
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: CramaColors.background,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -16,
            bottom: 120, // aligns with the dotted line
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: CramaColors.background,
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                _buildCardHeader(context),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Divider(color: Colors.white10),
                ),
                _buildClientInfoGrid(context),
                const SizedBox(height: 32),
                _buildReceiptBreakdown(context),

                // Dotted Line Separator
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Row(
                    children: List.generate(
                      40,
                      (index) => Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          color: index % 2 == 0
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                ),

                _buildQRCodeArea(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    CramaColors.tertiary,
                    CramaColors.onTertiaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.architecture_rounded,
                color: CramaColors.surface,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Maison Vanguard',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 20),
                ),
                Text(
                  'Haute Couture Studio',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'INVOICE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '#MV-2024-089',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClientInfoGrid(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BILLED TO',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Eleanor Vance',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                '482 Park Avenue, Penthouse B\nNew York, NY 10022',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'ISSUED ON',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text('Oct 10, 2024', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ],
    );
  }

  Widget _buildReceiptBreakdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ITEMIZED BREAKDOWN',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CramaColors.onSurfaceVariant,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        _buildReceiptItem(
          context,
          'Architectural Ballgown',
          'Custom fitting, structural wireframe base',
          '\$1,800.00',
        ),
        const SizedBox(height: 16),
        _buildReceiptItem(
          context,
          'Midnight Velvet Fabric',
          '12 yards, imported from Milan',
          '\$850.00',
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Divider(color: Colors.white10),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtotal',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            Text('\$2,650.00', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'GST (8%)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            Text('\$212.00', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Advance Paid',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            Text(
              '-\$378.00',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: CramaColors.tertiary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReceiptItem(
    BuildContext context,
    String title,
    String subtitle,
    String price,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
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
        Text(price, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildQRCodeArea(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.qr_code_2_rounded,
            size: 80,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'SCAN TO PAY SECURELY',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CramaColors.onSurfaceVariant,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 16,
      childAspectRatio: 1.0,
      children: [
        _buildActionButton(context, Icons.ios_share_rounded, 'Share'),
        _buildActionButton(context, Icons.download_rounded, 'Download PDF'),
        _buildActionButton(context, Icons.print_rounded, 'Print'),
        _buildActionButton(context, Icons.chat_bubble_rounded, 'WhatsApp'),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: CramaColors.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
