import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_text_field.dart';

class CustomersListScreen extends StatelessWidget {
  const CustomersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 32.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 900,
          ), // Max width from HTML max-w-4xl
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchSection(context),
              const SizedBox(height: 48),
              _buildCustomerCard(
                context: context,
                name: 'Eleanor Vance',
                tier: 'PLATINUM',
                tierColors: [const Color(0xFFE2E8F0), const Color(0xFF64748B)],
                phone: '+1 (555) 019-2834',
                lastVisit: 'Oct 24, 2023',
                balance: '\$14,500.00',
                avatarUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuB88ALZe05G8FEQRnjRhUb_obMDRo69kE2v2SjT5g_Tn8TaIKQ8ATr2_lHWSChCS7NwuzCxkNoCQW_zaMMdCRkHlllAwtV84gYSWKqnsj3BHm5_bfri--iVwTchhmPaE6518jfiF3UrWERCKS_sjc2Gr8bg7trlM5Nn6LUpA2dB4r4BOkGcE5OjJuId69uPapxohCdE9cQXS4upXYbb3ULdB0CNM21bXE1f8yNOErkiznJr4s3SyrJv',
                isEthereal: true,
              ),
              const SizedBox(height: 24),
              _buildCustomerCard(
                context: context,
                name: 'Julian Thorne',
                tier: 'GOLD',
                tierColors: [const Color(0xFFFDE68A), const Color(0xFFD97706)],
                phone: '+44 7700 900077',
                lastVisit: 'Nov 02, 2023',
                balance: '\$3,250.00',
                avatarUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBV-9G0HkK0-LVJj3mvEKB_CHtdwIjjRFea_-i0o7hZd5XS4-BQJJ8bK0BN650X1FbkNPWEcHxi6wSqJQQOMXFaR9Zm-Y-4VbMLqi0ujrBPRbnRXP7dRYDN2BJ3HEyydbmX-cenR-uasgCkn2-YIiFqiDbIWuKGiqS_WoXQ1DpeRNCBAOaqY4P0GSI5rqLkMRn7zw-6tLTNDLWz_Vdi8NtmLKs6rlAHozy9vqqK5EhV-MZRtg0ZIlGE',
                isEthereal: false,
              ),
              const SizedBox(height: 100), // Padding for mobile nav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: CramaTextField(
            label: '',
            hintText: 'Search customers...',
            prefixIcon: Icons.search_rounded,
          ),
        ),
        const SizedBox(width: 16),
        Container(
          height: 56,
          width: 56,
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.tune_rounded,
              color: CramaColors.onSurfaceVariant,
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerCard({
    required BuildContext context,
    required String name,
    required String tier,
    required List<Color> tierColors,
    required String phone,
    required String lastVisit,
    required String balance,
    required String avatarUrl,
    bool isEthereal = false,
  }) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return InkWell(
      onTap: () {
        // Navigation to profile would happen here
      },
      borderRadius: BorderRadius.circular(32),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: CramaColors.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          boxShadow: isEthereal
              ? [
                  BoxShadow(
                    color: CramaColors.tertiary.withValues(alpha: 0.15),
                    blurRadius: 40,
                  ),
                ]
              : [],
        ),
        child: Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: isDesktop
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            // Left: Info
            Expanded(
              flex: isDesktop ? 1 : 0,
              child: Row(
                children: [
                  _buildAvatar(avatarUrl, tier, tierColors, isEthereal),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall?.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.call_rounded,
                              size: 16,
                              color: CramaColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                phone,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: CramaColors.onSurfaceVariant,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.history_rounded,
                              size: 16,
                              color: CramaColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Last Visit: $lastVisit',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: CramaColors.onSurfaceVariant
                                          .withValues(alpha: 0.7),
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (!isDesktop) ...[
              const SizedBox(height: 24),
              const Divider(color: Colors.white10),
              const SizedBox(height: 24),
            ],

            // Right: Financials & Actions
            Column(
              crossAxisAlignment: isDesktop
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: isDesktop
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PENDING BALANCE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      balance,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: isEthereal
                            ? CramaColors.tertiaryFixedDim
                            : CramaColors.onSurface,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIconButton(Icons.chat_bubble_outline_rounded),
                    const SizedBox(width: 12),
                    _buildIconButton(Icons.phone_outlined),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            CramaColors.surfaceVariant,
                            CramaColors.surface,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Text(
                        'Orders',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(
    String url,
    String tier,
    List<Color> tierColors,
    bool isEthereal,
  ) {
    return SizedBox(
      width: 104, // 96 + border buffer
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              boxShadow: isEthereal
                  ? [
                      BoxShadow(
                        color: CramaColors.tertiary.withValues(alpha: 0.2),
                        blurRadius: 20,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 20,
                      ),
                    ],
              image: DecorationImage(
                image: NetworkImage(url),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: tierColors),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4),
                ],
              ),
              child: Text(
                tier,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: CramaColors.background,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Icon(icon, size: 20, color: CramaColors.onSurface),
    );
  }
}
