import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class UniversalSearchScreen extends StatelessWidget {
  const UniversalSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
              child: Container(
                color: CramaColors.background.withValues(alpha: 0.95),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    _buildSearchHeader(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildRecentSearches(context),
                            const SizedBox(height: 40),
                            _buildAISmartQuery(context),
                            const SizedBox(height: 40),
                            _buildClientsResults(context),
                            const SizedBox(height: 40),
                            _buildOrdersResults(context),
                            const SizedBox(height: 80), // Padding
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: CramaColors.tertiary.withValues(alpha: 0.1),
              blurRadius: 15,
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 24),
            const Icon(Icons.search_rounded, color: CramaColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                autofocus: true,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CramaColors.primary,
                  fontSize: 20,
                ),
                decoration: InputDecoration(
                  hintText: 'Search everything...',
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
                    fontSize: 20,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: CramaColors.surfaceVariant,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: CramaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                '⌘ K',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: CramaColors.onSurfaceVariant,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RECENT',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CramaColors.onSurfaceVariant,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildRecentChip(context, 'Velvet Tuxedo Order'),
            _buildRecentChip(context, 'Elena Rostova'),
            _buildRecentChip(context, 'Invoice #8842'),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentChip(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.history_rounded,
            size: 14,
            color: CramaColors.onSurface.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildAISmartQuery(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CramaColors.primaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: CramaColors.tertiary.withValues(alpha: 0.15),
            blurRadius: 40,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            bottom: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    CramaColors.tertiary.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CramaColors.tertiary.withValues(alpha: 0.2),
                    ),
                    child: const Icon(
                      Icons.psychology_rounded,
                      size: 18,
                      color: CramaColors.tertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'AI INTELLIGENCE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '"Find all overdue velvet orders from last season"',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: CramaColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Searching across 12 orders, 4 clients, and inventory...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClientsResults(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CLIENTS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                letterSpacing: 2,
              ),
            ),
            Text(
              '2 found',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(color: Colors.white10),
        const SizedBox(height: 8),
        _buildClientItem(
          context,
          'Elena Rostova',
          'VIP',
          'Last visit: 2 days ago • 14 Measurements on file',
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBb-HqAkRdaFGrqULotuksZMh-kEVDYoKX9RGFQkOEIehh51pBnL97RRXzB0ITpePmVCv8_UHFJBIvLfUGwJVGrKZWPqq8Z2nIX22p--vNb4AskMffpZZmAWG1X5ZzPdyciDyxn8YQeSRFNExkQGADCI319yBt-xxrEtpsVciE3lYFYq3F-viJqMwBIOiNSc0upvnBb187eIrumoRk0Z8Y7Bq6oYGbwrNmbz2XceGf9vz5yJL3lWwY-',
        ),
      ],
    );
  }

  Widget _buildClientItem(
    BuildContext context,
    String name,
    String tag,
    String details,
    String avatarUrl,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Row(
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
                Row(
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: CramaColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: CramaColors.tertiary.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 10,
                          color: CramaColors.tertiary,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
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

  Widget _buildOrdersResults(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ORDERS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                letterSpacing: 2,
              ),
            ),
            Text(
              '3 found',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(color: Colors.white10),
        const SizedBox(height: 16),
        Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(
              flex: isDesktop ? 1 : 0,
              child: _buildOrderCard(
                context,
                'ORD-2024-089',
                'Midnight Velvet Tuxedo',
                'In Production',
                CramaColors.tertiary,
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBFMsej5777Tj0nyqXtJq_6y4RL4DMF5pRXv07qaLMP4YQhr96BwrlR7GIlqbzbnk_XQaPKWbNUCQ9I-URR14oBxFk3lLDkyRJ4qDkg_rMLPuP-B8tiQP4hG1vgFVX7C9MpklZVH-RnxVlJ1VvkouNzRCb70b9yIU90U-HyLMLeJi3YLYRCPhHy66QAPvJEp9fGJKEPsjmuTZGh69P6kpuPypfYeniIwsIPutLbIznCTwIx-sdw_6ue',
              ),
            ),
            SizedBox(width: isDesktop ? 16 : 0, height: isDesktop ? 0 : 16),
            Expanded(
              flex: isDesktop ? 1 : 0,
              child: _buildOrderCard(
                context,
                'ORD-2024-072',
                'Silk Organza Blouse',
                'Ready for Fitting',
                CramaColors.outlineVariant,
                icon: Icons.checkroom_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    String id,
    String title,
    String status,
    Color statusColor, {
    String? imageUrl,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CramaColors.primaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 80,
            decoration: BoxDecoration(
              color: CramaColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: icon != null
                ? Icon(
                    icon,
                    color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: CramaColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      status,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CramaColors.onSurfaceVariant,
                        fontSize: 12,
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
}
