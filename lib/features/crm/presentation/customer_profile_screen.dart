import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Ambient Shader / Pulse Background placeholder
          Positioned.fill(
            child: Opacity(
              opacity: 0.4,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topLeft,
                    radius: 2.0,
                    colors: [Color(0xFF0D1C2D), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          // Main Scrollable Content
          SingleChildScrollView(
            padding: EdgeInsets.only(
              top: 100, // Header
              bottom: 120, // Mobile Nav spacing if needed
              left: isDesktop ? 48.0 : 20.0,
              right: isDesktop ? 48.0 : 20.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    _buildHeroSection(context, isDesktop),
                    const SizedBox(height: 80),
                    _buildBentoGrid(context, isDesktop),
                    const SizedBox(height: 80),
                    _buildIntelligenceSection(context),
                    const SizedBox(height: 80),
                    _buildHistoryAndGallery(context, isDesktop),
                    const SizedBox(height: 80),
                    _buildNotesSection(context),
                  ],
                ),
              ),
            ),
          ),

          // Top Header
          _buildTopHeader(context),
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
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: CramaColors.primary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text(
                  'Customer Intelligence',
                  style: Theme.of(
                    context,
                  ).textTheme.displaySmall?.copyWith(fontSize: 24),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: CramaColors.primary,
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

  Widget _buildHeroSection(BuildContext context, bool isDesktop) {
    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.center,
      mainAxisAlignment: isDesktop
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        Container(
          width: isDesktop ? 256 : 192,
          height: isDesktop ? 256 : 192,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: CramaColors.surfaceVariant, width: 2),
            boxShadow: [
              BoxShadow(
                color: CramaColors.tertiary.withValues(alpha: 0.15),
                blurRadius: 40,
              ),
            ],
            image: const DecorationImage(
              image: NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuADvbUY90TnK5NObprNwicOx5nfBalha5yZt1gfoKy8WuMi0kn7YLc7WfN9EjjoD-_uaXuKknRjVOIH8dTHhl3Gg4z_tbUDYb7A1ZuS_ma0Dgdq8cDddsMmJLbS8AKMBoapcdUoXW041p1r0KzVnPpNVaOhRs01jojPI2pOS15sO0V054G2TfxrsLpDQZGXUUebIKUmnUUHJnGCvRI-8svL6d60cGjjz6kBcRr-9iAs5lHhYgkbdA6d',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(width: isDesktop ? 48 : 0, height: isDesktop ? 0 : 32),
        Expanded(
          flex: isDesktop ? 1 : 0,
          child: Column(
            crossAxisAlignment: isDesktop
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Eleanor Vance',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(width: 16),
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
                      'PLATINUM',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.tertiary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'High-net-worth client. Preferences lean towards architectural silhouettes and deep jewel tones.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
                textAlign: isDesktop ? TextAlign.left : TextAlign.center,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: isDesktop
                    ? WrapAlignment.start
                    : WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          CramaColors.primaryFixed,
                          CramaColors.surfaceVariant,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.mail_rounded,
                          size: 18,
                          color: CramaColors.onPrimaryFixed,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Contact',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: CramaColors.onPrimaryFixed,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: CramaColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Schedule Fitting',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: CramaColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBentoGrid(BuildContext context, bool isDesktop) {
    final children = [
      Expanded(child: _buildMeasurementsCard(context)),
      SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
      Expanded(child: _buildFinancialsCard(context)),
    ];

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    } else {
      return Column(children: children);
    }
  }

  Widget _buildMeasurementsCard(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.straighten_rounded,
                    color: CramaColors.tertiary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Measurements',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 24),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'Timeline',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.tertiary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 14,
                    color: CramaColors.tertiary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildMeasurementItem(context, 'Chest', '34"', '-0.5"'),
              _buildMeasurementItem(context, 'Waist', '26"', 'Stable'),
              _buildMeasurementItem(context, 'Hips', '36"', 'Stable'),
              _buildMeasurementItem(context, 'Shoulder', '16"', null),
            ],
          ),
          const SizedBox(height: 24),
          // Mock Sparkline
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSparkBar(0.3),
                _buildSparkBar(0.4),
                _buildSparkBar(0.3),
                _buildSparkBar(0.5),
                _buildSparkBar(0.7),
                _buildSparkBar(0.85),
                _buildSparkBar(0.7),
                _buildSparkBar(1.0, isGlow: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSparkBar(double heightFactor, {bool isGlow = false}) {
    return FractionallySizedBox(
      heightFactor: heightFactor,
      child: Container(
        width: 4,
        decoration: BoxDecoration(
          color: CramaColors.tertiary.withValues(alpha: isGlow ? 1.0 : 0.5),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          boxShadow: isGlow
              ? [
                  BoxShadow(
                    color: CramaColors.tertiary.withValues(alpha: 0.8),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
      ),
    );
  }

  Widget _buildMeasurementItem(
    BuildContext context,
    String label,
    String value,
    String? change,
  ) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: CramaColors.surfaceVariant, width: 2),
        ),
      ),
      padding: const EdgeInsets.only(left: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: Theme.of(context).textTheme.displaySmall),
              if (change != null) ...[
                const SizedBox(width: 8),
                Text(
                  change,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: CramaColors.tertiary),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialsCard(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_rounded,
                color: CramaColors.secondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Account Status',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'TOTAL LIFETIME SPEND',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
              letterSpacing: 1.5,
            ),
          ),
          Text('\$42,500', style: Theme.of(context).textTheme.displayLarge),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(color: Colors.white10),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PENDING BALANCE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '\$14,500',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: CramaColors.error,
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
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  'View Invoices',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIntelligenceSection(BuildContext context) {
    return CramaCard(
      hasGlow: true,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: CramaColors.tertiary,
              ),
              const SizedBox(width: 8),
              Text(
                'Atelier Intelligence',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildAIPill(
                context,
                Icons.check_circle_rounded,
                'Recommend Fit Adjustment based on 2% waist reduction',
                true,
              ),
              _buildAIPill(
                context,
                Icons.lightbulb_rounded,
                'Suggest Midnight Velvet for upcoming Gala Season',
                false,
              ),
              _buildAIPill(
                context,
                Icons.history_rounded,
                'Client hasn\'t ordered silk in 14 months',
                false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIPill(
    BuildContext context,
    IconData icon,
    String text,
    bool isPrimary,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary
            ? CramaColors.tertiary.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: isPrimary
              ? CramaColors.tertiary.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isPrimary ? CramaColors.tertiary : CramaColors.secondary,
          ),
          const SizedBox(width: 8),
          Text(text, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  Widget _buildHistoryAndGallery(BuildContext context, bool isDesktop) {
    final children = [
      Expanded(flex: 1, child: _buildTimeline(context)),
      SizedBox(width: isDesktop ? 24 : 0, height: isDesktop ? 0 : 24),
      Expanded(flex: 2, child: _buildGallery(context)),
    ];

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    } else {
      return Column(children: children);
    }
  }

  Widget _buildTimeline(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, color: CramaColors.secondary),
              const SizedBox(width: 8),
              Text(
                'Order Timeline',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildTimelineItem(
            context,
            'IN PROGRESS',
            'Midnight Velvet Suit',
            'Final Fitting Scheduled',
            true,
          ),
          _buildTimelineItem(
            context,
            'DELIVERED • OCT 2023',
            'Emerald Silk Gown',
            'Archived Pattern #A492',
            false,
          ),
          _buildTimelineItem(
            context,
            'DELIVERED • APR 2023',
            'Ivory Crepe Trousers',
            'Archived Pattern #A311',
            false,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    String status,
    String title,
    String subtitle,
    bool isActive,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0, left: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -22,
            top: 8,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isActive
                    ? CramaColors.tertiary
                    : Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                boxShadow: isActive
                    ? [BoxShadow(color: CramaColors.tertiary, blurRadius: 10)]
                    : [],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isActive
                        ? CramaColors.tertiary
                        : CramaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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

  Widget _buildGallery(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: CramaColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Favourite Designs',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 24),
                  ),
                ],
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: CramaColors.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildGalleryItem(
                  context,
                  'STUDY 01',
                  'Emerald Drape Concept',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuCzwc5--pJasYM0bHpyQZYq7vfaG-Ka7MwGA_9nJI1Mt4oEAAzbOa7AfJXzi_YS_jnCdfFKzKuG_TEg8VmKdtBf-bphtC563DglUK93WvSGUNHrGF4xf2db2gB6C0HxZ5PGgdk9trc2xUJfUsaKrXFX9TYMGTuxQ4Xtcqi_ZfHiay0AupR8gBjoL7AD5QpqIN4XJ3JZTjbZWMdF1eAWCi0Nw3xxRdrguy_IYbYMp2JulRrBm6IRUtCl',
                ),
                const SizedBox(width: 16),
                _buildGalleryItem(
                  context,
                  'STUDY 02',
                  'Midnight Tailoring',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuCJ2tt4QK668JJ1Hc5vqW2-mTZ2FqNXS9YQd2B85gBoQ94LIZsVY4F_m1vmvoKTACZjD5nBxAmIHyW8_yGgJ3YUlOtXlqYm0m-iP34BQrEVuHvOYFo4TNEX5a3AaXkS9_X3uOqJrHE0y_xASceGDLg8yEZqVpbgOVQqUZI-UnATcajtdtTy4cKwSTz67wZ2Kt5jcUkbU0aB3NKwbzl6aTmHENHq9ITo2xAFmeWzLF7Zsi5TW1gjRvqD',
                ),
                const SizedBox(width: 16),
                _buildGalleryAddButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryItem(
    BuildContext context,
    String subtitle,
    String title,
    String imageUrl,
  ) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 192,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: CramaColors.tertiary),
                ),
                const SizedBox(height: 4),
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryAddButton(BuildContext context) {
    return Container(
      width: 250,
      height: 260, // approximate match for gallery item total height
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_photo_alternate_outlined,
              size: 40,
              color: CramaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'Add to Moodboard',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    return CramaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: CramaColors.secondary),
              const SizedBox(width: 8),
              Text(
                'Atelier Notes',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              maxLines: 4,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Add confidential notes...',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
