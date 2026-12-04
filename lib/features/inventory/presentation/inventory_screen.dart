import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 48.0 : 20.0,
            vertical: 32.0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearchSection(context, isDesktop),
                  const SizedBox(height: 48),
                  _buildInventoryGrid(context, isDesktop),
                  const SizedBox(height: 120), // Mobile Nav + FAB spacing
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: isDesktop ? 48.0 : 100.0,
          right: isDesktop ? 48.0 : 20.0,
          child: FloatingActionButton(
            onPressed: () {},
            backgroundColor: CramaColors.surfaceContainerHighest,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.add_rounded, color: CramaColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchSection(BuildContext context, bool isDesktop) {
    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      children: [
        Container(
          width: isDesktop ? 500 : double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: CramaColors.surfaceContainerLow.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 24),
              const Icon(
                Icons.search_rounded,
                color: CramaColors.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search archive by weave, supplier or ref...',
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CramaColors.onSurfaceVariant.withValues(
                        alpha: 0.6,
                      ),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.barcode_reader,
                  color: CramaColors.onSurfaceVariant,
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
        if (!isDesktop) const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: CramaColors.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.filter_list_rounded,
                size: 18,
                color: CramaColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'REFINE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryGrid(BuildContext context, bool isDesktop) {
    return Wrap(
      spacing: 32,
      runSpacing: 32,
      children: [
        _buildInventoryCard(
          context: context,
          isDesktop: isDesktop,
          title: 'Midnight Velvet',
          quantity: '14y',
          supplier: 'Viganò Mills, Italy',
          cost: '\$185.00/y',
          sell: '\$420.00/y',
          status: 'RUNNING LOW',
          statusColor: CramaColors.error,
          aiInsight:
              'Predicted stock out in 12 days based on current bespoke coat orders. Reorder recommended.',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuD7eeJQj-hnWw-uEixBYRsMJKwvjS_ZQxOC0aRQSkHRCOvMdo9inqwC6rzznyS52m735z4s-Vt7h0tnB4If7NdTKCzSiUr5zKZauIZZtlGvQO9rhft8qj8T9KS-YFSSgHDaTswXqBlTn0_7h8pSnG0gR_ap2l9TkF76xYG7NmTaYQ6-JMvOFTbd26jBXrEsHJC1PP_04rFMfKnKwn6TEmnHkzajUBjyru_2oZUE0xnEwlXHWrvUd5eK',
        ),
        _buildInventoryCard(
          context: context,
          isDesktop: isDesktop,
          title: 'Italian Silk',
          quantity: '120y',
          supplier: 'Tessitura Luigi, Milan',
          cost: '\$95.00/y',
          sell: '\$280.00/y',
          status: 'OPTIMAL',
          statusColor: CramaColors.tertiary,
          aiInsight:
              'Current levels support 45 typical dress commissions. Usage velocity is stable.',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuCD852labzAzqGzmtMDHSMExIkHshZLBaMBAzz-z9c5wlFSqCW5Lgl9kns7kr-UOo73CPq0W-6ZOcBtuX4wsfKJGgwtozVNNhLZxD-UAJJEFTHxYShvitP_9HBmXMMSEpAszoJg20l0PkkvAykzLoH1eW8OjOOjIzAyx0DD8502WUuaLmTBMZWaccxhHR_gkfbwlMXw8S95PTsQzfjNlc8uHZqwzJkwctHeWDIgxm1PC9u8GsTb9T1w',
        ),
        _buildInventoryCard(
          context: context,
          isDesktop: isDesktop,
          title: 'Emerald Crepe',
          quantity: '68y',
          supplier: 'Fox Brothers, UK',
          cost: '\$110.00/y',
          sell: '\$315.00/y',
          status: 'OPTIMAL',
          statusColor: CramaColors.tertiary,
          aiInsight:
              'Emerald tones trending up for Fall collections. Consider reserving 20y for VIP clients.',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBJlw-lLSV81D173hvo3pH4hspV7D0LJZdFhLQPigp8xN7vGCurvBkMLXLk-zfS-ZGNMoLywb-lzOdkq_YoaUwomfhaUYOGGtuy-Cde-OdlXYNh38jhUJVpkuSLJwEekaFHKzdz6aHAje95v0CKYSJVaUIpjdclKiOecA6MGrRRAKVwVbnzPEwJ-WsS-Ew2OCX--lnElfpC3WGhkV1FJ5fJynOKSWr6TK6C2mr_dCIPkjt_6A2TwhCO',
        ),
      ],
    );
  }

  Widget _buildInventoryCard({
    required BuildContext context,
    required bool isDesktop,
    required String title,
    required String quantity,
    required String supplier,
    required String cost,
    required String sell,
    required String status,
    required Color statusColor,
    required String aiInsight,
    required String imageUrl,
  }) {
    // Dynamic width calculation based on desktop vs mobile for a 3-column-ish layout on ultra-wide
    double cardWidth = isDesktop ? 450 : double.infinity;

    return Container(
      width: cardWidth,
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainerLowest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.05),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 256,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Align(
              alignment: Alignment.topRight,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CramaColors.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: statusColor, blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      status,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 24),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                quantity,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 24,
                  color: CramaColors.secondary,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            supplier,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COST',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant.withValues(
                          alpha: 0.6,
                        ),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(cost, style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELL',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant.withValues(
                          alpha: 0.6,
                        ),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sell,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: CramaColors.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CramaColors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: CramaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: CramaColors.tertiary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'AI Insight: ',
                          style: TextStyle(
                            color: CramaColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: aiInsight),
                      ],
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
}
