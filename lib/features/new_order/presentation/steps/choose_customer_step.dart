import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'package:crama/shared/widgets/crama_selectable_card.dart';
import 'package:crama/shared/widgets/crama_text_field.dart';
import 'package:crama/shared/widgets/crama_button.dart';

class ChooseCustomerStep extends StatefulWidget {
  final VoidCallback onContinue;

  const ChooseCustomerStep({super.key, required this.onContinue});

  @override
  State<ChooseCustomerStep> createState() => _ChooseCustomerStepState();
}

class _ChooseCustomerStepState extends State<ChooseCustomerStep> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(
            top: 120, // Account for Header
            bottom: 160, // Account for Footer
            left: isDesktop ? 48.0 : 20.0,
            right: isDesktop ? 48.0 : 20.0,
          ),
          child: Column(
            children: [
              _buildSearchArea(context),
              const SizedBox(height: 64),
              _buildCustomerGrid(context, isDesktop),
            ],
          ),
        ),

        // Bottom Action Bar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomBar(context, isDesktop),
        ),
      ],
    );
  }

  Widget _buildSearchArea(BuildContext context) {
    return Column(
      children: [
        Text(
          'Select Customer',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 32),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: const CramaTextField(
            label: '',
            hintText: 'Search by name, email, or company...',
            prefixIcon: Icons.search_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerGrid(BuildContext context, bool isDesktop) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 3 : 1,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      childAspectRatio: isDesktop ? 1.5 : 2.5,
      children: [
        _buildNewCustomerCard(),
        _buildCustomerCard(
          index: 1,
          name: 'Aria Vance',
          company: 'Nexus Industries',
          tier: 'Platinum',
          tierColor: CramaColors.tertiary,
          lastOrder: '2 days ago',
        ),
        _buildCustomerCard(
          index: 2,
          name: 'Elias Thorne',
          company: 'Lumina Creative',
          tier: 'Gold',
          tierColor: CramaColors.secondary,
          lastOrder: '1 week ago',
        ),
        _buildCustomerCard(
          index: 3,
          name: 'Marcus Reed',
          company: 'Independent',
          tier: 'Standard',
          tierColor: CramaColors.outline,
          lastOrder: '3 weeks ago',
        ),
      ],
    );
  }

  Widget _buildNewCustomerCard() {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(32),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0B).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: CramaColors.surfaceVariant,
            style: BorderStyle
                .solid, // Dash borders aren't natively supported in BoxDecoration without package, so using solid for now
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: CramaColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 32,
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text('New Customer', style: Theme.of(context).textTheme.bodyLarge),
            Text(
              'Create a fresh profile',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard({
    required int index,
    required String name,
    required String company,
    required String tier,
    required Color tierColor,
    required String lastOrder,
  }) {
    return CramaSelectableCard(
      isSelected: _selectedIndex == index,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: CramaColors.surfaceVariant,
                      width: 2,
                    ),
                    color: CramaColors.surfaceContainerHigh,
                  ),
                  child: Center(
                    child: Text(
                      name.substring(0, 2).toUpperCase(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tierColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: tierColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    tier,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: tierColor),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              name,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              company,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 14,
                  color: CramaColors.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  'Last order: $lastOrder',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 24.0,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            CramaColors.background,
            CramaColors.background.withValues(alpha: 0.9),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isDesktop && _selectedIndex == null)
            Padding(
              padding: const EdgeInsets.only(right: 24.0),
              child: Text(
                'Select a customer to continue',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ),
          SizedBox(
            width: 200,
            child: CramaButton(
              label: 'Continue',
              icon: Icons.arrow_forward_rounded,
              onPressed: _selectedIndex != null ? widget.onContinue : () {},
              type: _selectedIndex != null
                  ? CramaButtonType.primary
                  : CramaButtonType.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
