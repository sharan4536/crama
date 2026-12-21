import 'package:flutter/material.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import 'package:go_router/go_router.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 48.0 : 20.0,
                vertical: 32.0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EditorialHeader(
                      eyebrow: context.tr('Behind the scenes'),
                      title: context.tr('A studio, well considered.'),
                      subtitle: context.tr(
                        'Your team, your business, and all the finer details.',
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildSection(context, 'Business Management', [
                      _buildMenuItem(
                        context,
                        Icons.point_of_sale_rounded,
                        'Retail POS & Returns',
                        () => context.push('/pos'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.checkroom_rounded,
                        'Ready-to-Wear SKUs',
                        () => context.go('/inventory?tab=skus'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.checkroom_outlined,
                        'Garment Master & Fabric Estimates',
                        () => context.push('/garment-master'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.people_rounded,
                        'Workers',
                        () {
                          context.push('/workers');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.access_time_rounded,
                        'Attendance',
                        () {
                          context.push('/workers?tab=attendance');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.account_balance_wallet_rounded,
                        'Payroll',
                        () {
                          context.push('/workers?tab=payroll');
                        },
                      ),
                    ]),
                    const SizedBox(height: 24),
                    _buildSection(context, 'Finances & Insights', [
                      _buildMenuItem(
                        context,
                        Icons.receipt_long_outlined,
                        'Invoices & Credits',
                        () => context.push('/billing'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.bar_chart_rounded,
                        'Reports & Analytics',
                        () {
                          context.push('/analytics');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.receipt_long_rounded,
                        'Expenses',
                        () => context.push('/expenses'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.request_quote_rounded,
                        'Tax settings',
                        () => context.push('/finance-settings'),
                      ),
                    ]),
                    const SizedBox(height: 24),
                    _buildSection(context, 'Settings & Support', [
                      _buildMenuItem(
                        context,
                        Icons.business_rounded,
                        'Business Profile',
                        () => context.push('/settings'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.store_rounded,
                        'Branches',
                        () => _showComingSoon(context, 'Branches'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.workspace_premium_rounded,
                        'Subscription',
                        () {
                          context.push('/subscription');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.settings_rounded,
                        'Settings',
                        () {
                          context.push('/settings');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.psychology_rounded,
                        'AI Settings',
                        () {
                          context.push('/intelligence');
                        },
                      ),
                      _buildMenuItem(
                        context,
                        Icons.language_rounded,
                        CramaLocale.maybeOf(context) != null
                            ? '${context.tr('Language')} · ${CramaLocale.maybeOf(context)!.currentLanguage.nativeName}'
                            : context.tr('Language'),
                        () => showLanguageSelector(context),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.help_outline_rounded,
                        'Support & Help',
                        () => _showComingSoon(context, 'Support & Help'),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.info_outline_rounded,
                        'About',
                        () => _showComingSoon(context, 'About'),
                      ),
                    ]),
                    const SizedBox(height: 120), // Padding for bottom nav
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('{feature} feature is coming soon!', {
            'feature': context.tr(feature),
          }),
        ),
        backgroundColor: CramaColors.surfaceVariant,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 12.0),
          child: Text(
            context.tr(title),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant,
              letterSpacing: context.isIndicLocale ? 0 : 1.5,
            ),
          ),
        ),
        CramaCard(
          padding: EdgeInsets.zero,
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Row(
            children: [
              Icon(icon, color: CramaColors.onSurfaceVariant, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  context.tr(label),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: CramaColors.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
