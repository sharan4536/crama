import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class CopilotScreen extends StatelessWidget {
  const CopilotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Subtle Shader Fallback Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF02080E),
                    const Color(0xFF050F19),
                    const Color(0xFF0A1624),
                    CramaColors.tertiary.withValues(alpha: 0.05),
                  ],
                  stops: const [0.0, 0.4, 0.8, 1.0],
                ),
              ),
            ),
          ),

          Row(
            children: [
              if (isDesktop) _buildSideNav(context),
              Expanded(
                child: Stack(
                  children: [
                    // System Status Header
                    Positioned(
                      top: isDesktop ? 32 : 80,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF0A0A0B,
                            ).withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: CramaColors.tertiary.withValues(
                                  alpha: 0.15,
                                ),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: CramaColors.tertiary,
                                  boxShadow: [
                                    BoxShadow(
                                      color: CramaColors.tertiary,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Core Intelligence Active',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: CramaColors.tertiary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  '•',
                                  style: TextStyle(
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  'Context: Global Boutique Data',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: CramaColors.onSurfaceVariant,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Chat Feed
                    Positioned.fill(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          top: isDesktop ? 100 : 140,
                          bottom: 140,
                          left: isDesktop ? 48.0 : 20.0,
                          right: isDesktop ? 48.0 : 20.0,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1024),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildWelcomeMessage(context),
                                const SizedBox(height: 32),
                                _buildUserMessage(
                                  context,
                                  'Can you give me a quick rundown of yesterday\'s performance for the Silk collection? Also, any insights on Elena\'s recent purchases?',
                                ),
                                const SizedBox(height: 24),
                                _buildAIMessage(context),
                                const SizedBox(height: 16),
                                _buildSuggestionChips(context),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Floating Input Bar
                    Positioned(
                      bottom: isDesktop ? 48 : 96,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 800),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF0A0A0B,
                                ).withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black45,
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                      color: CramaColors.onSurfaceVariant,
                                    ),
                                    onPressed: () {},
                                  ),
                                  Expanded(
                                    child: TextField(
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                      decoration: InputDecoration(
                                        hintText: 'Ask Copilot anything...',
                                        hintStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: CramaColors
                                                  .onSurfaceVariant
                                                  .withValues(alpha: 0.5),
                                            ),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.mic_rounded,
                                      color: CramaColors.tertiary,
                                    ),
                                    onPressed: () {},
                                  ),
                                  Container(
                                    margin: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          CramaColors.surfaceTint,
                                          CramaColors.surfaceVariant,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        size: 18,
                                        color: CramaColors.onSurface,
                                      ),
                                      onPressed: () {},
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (!isDesktop) _buildMobileHeader(context),
        ],
      ),
    );
  }

  Widget _buildSideNav(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainerLowest.withValues(alpha: 0.9),
        border: Border(
          right: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        CramaColors.surfaceBright,
                        CramaColors.surfaceContainer,
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: const Icon(
                    Icons.account_circle_rounded,
                    color: CramaColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CRAMA',
                      style: Theme.of(
                        context,
                      ).textTheme.displaySmall?.copyWith(fontSize: 24),
                    ),
                    Text(
                      'Boutique User',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          _buildNavItem(context, Icons.grid_view_rounded, 'Workspace', false),
          _buildNavItem(
            context,
            Icons.psychology_rounded,
            'Intelligence',
            true,
          ),
          _buildNavItem(context, Icons.storage_rounded, 'Storage', false),
          _buildNavItem(context, Icons.settings_rounded, 'Settings', false),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'v1.0.4',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    bool isActive,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.transparent,
        border: Border(
          left: BorderSide(
            color: isActive ? CramaColors.tertiary : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive
                ? CramaColors.tertiary
                : CramaColors.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isActive
                    ? CramaColors.tertiary
                    : CramaColors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: CramaColors.surface.withValues(alpha: 0.8),
          border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.menu_rounded, color: CramaColors.onSurfaceVariant),
            Text(
              'CRAMA',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontSize: 20),
            ),
            const Icon(
              Icons.account_circle_rounded,
              color: CramaColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeMessage(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.psychology_rounded,
          size: 48,
          color: CramaColors.tertiary,
        ),
        const SizedBox(height: 16),
        Text(
          'Boutique Copilot',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            'I\'m analyzing your latest sales metrics and inventory levels. How can I assist with your boutique management today?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildUserMessage(BuildContext context, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: CramaColors.surfaceContainerHigh,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
                topRight: Radius.circular(4),
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '10:42 AM',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: CramaColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildAIMessage(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CramaColors.tertiary.withValues(alpha: 0.2),
                border: Border.all(
                  color: CramaColors.tertiary.withValues(alpha: 0.3),
                ),
              ),
              child: const Icon(
                Icons.psychology_rounded,
                size: 14,
                color: CramaColors.tertiary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Copilot',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth:
                MediaQuery.of(context).size.width * (isDesktop ? 0.7 : 0.95),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(24),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
                topLeft: Radius.circular(4),
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              boxShadow: [
                BoxShadow(
                  color: CramaColors.tertiary.withValues(alpha: 0.15),
                  blurRadius: 40,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Certainly. Here is the summary for the Silk collection yesterday, along with a business memory recall for Elena.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 24),
                Builder(
                  builder: (context) {
                    final cards = Flex(
                      direction: isDesktop ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: isDesktop ? 1 : 0,
                          child: _buildKPICard(context),
                        ),
                        SizedBox(
                          width: isDesktop ? 16 : 0,
                          height: isDesktop ? 0 : 16,
                        ),
                        Expanded(
                          flex: isDesktop ? 1 : 0,
                          child: _buildMemoryCard(context),
                        ),
                      ],
                    );
                    return isDesktop ? IntrinsicHeight(child: cards) : cards;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Based on Elena\'s reservation, would you like me to draft a personalized follow-up invoice or check stock availability for complementary accessories?',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKPICard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 16,
                    color: CramaColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'SILK REV (24H)',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: CramaColors.tertiary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: CramaColors.tertiary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '+14.2%',
                  style: TextStyle(
                    fontSize: 10,
                    color: CramaColors.tertiary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '\$4,250',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 4),
          Text(
            '12 items sold across 3 locations',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.memory_rounded,
                size: 16,
                color: CramaColors.tertiary,
              ),
              const SizedBox(width: 8),
              Text(
                'BUSINESS MEMORY: ELENA V.',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.tertiary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: Colors.white10),
          ),
          _buildMemoryRow(
            context,
            'Last visit: ',
            '2 days ago',
            ' (Milan flagship)',
            CramaColors.surfaceTint,
          ),
          const SizedBox(height: 8),
          _buildMemoryRow(
            context,
            'Lifetime Value: ',
            '\$28,400',
            ' (VIP Tier)',
            CramaColors.surfaceTint,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: CramaColors.tertiary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Prefers evening wear; reserved a Silk Evening Gown.',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryRow(
    BuildContext context,
    String prefix,
    String highlight,
    String suffix,
    Color dotColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 6,
          height: 6,
          decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.labelSmall,
              children: [
                TextSpan(text: prefix),
                TextSpan(
                  text: highlight,
                  style: TextStyle(color: dotColor),
                ),
                TextSpan(text: suffix),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionChips(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildChip(context, Icons.edit_document, 'Draft invoice for Elena'),
        _buildChip(
          context,
          Icons.inventory_2_rounded,
          'Inventory forecast for Silk',
        ),
        _buildChip(context, Icons.mail_rounded, 'Draft follow-up email'),
      ],
    );
  }

  Widget _buildChip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CramaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: CramaColors.onSurface),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
