import 'package:flutter/material.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_scaffold.dart';
import '../../../shared/widgets/crama_text_field.dart';
import '../../../shared/widgets/crama_order_card.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/crama_button.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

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
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSearchAndFilter(context),
                  const SizedBox(height: 32),
                  _buildOrderList(context),
                  // Padding for FAB and Bottom Nav
                  const SizedBox(height: 120),
                ]),
              ),
            ),
          ],
        ),
        
        // FAB
        Positioned(
          bottom: isDesktop ? 48.0 : 100.0,
          right: isDesktop ? 48.0 : 20.0,
          child: _buildFAB(context, isDesktop),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: CramaTextField(
            label: '', // Hidden label for this specific inline use case
            hintText: 'Search orders, clients, or items...',
            prefixIcon: Icons.search_rounded,
          ),
        ),
        const SizedBox(width: 16),
        Container(
          // Aligning height with CramaTextField
          height: 56, 
          width: 56,
          // Move up slightly to offset the lack of label taking space in CramaTextField
          margin: const EdgeInsets.only(top: 10), 
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0B).withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20,
              )
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.filter_list_rounded, color: CramaColors.primary),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildOrderList(BuildContext context) {
    return Column(
      children: [
        CramaOrderCard(
          orderId: 'ORD-8924',
          customerName: 'Elena Rostova',
          itemDescription: 'Bespoke Gown',
          date: 'Oct 24',
          total: 4200,
          balance: 2100,
          progressPercent: 0.5,
          progressLabel: 'Fitting 1',
          status: OrderStatus.inProgress,
          onTap: () {},
        ),
        const SizedBox(height: 24),
        CramaOrderCard(
          orderId: 'ORD-8921',
          customerName: 'Marcus Thorne',
          itemDescription: 'Tailored Suit',
          date: 'Oct 18',
          total: 3850,
          balance: 0,
          progressPercent: 1.0,
          progressLabel: 'Completed',
          status: OrderStatus.ready,
          onTap: () {},
        ),
        const SizedBox(height: 24),
        CramaOrderCard(
          orderId: 'ORD-8910',
          customerName: 'Sarah Jenkins',
          itemDescription: 'Leather Holdall',
          date: 'Oct 12',
          total: 1200,
          balance: 0,
          progressPercent: 1.0,
          progressLabel: '',
          status: OrderStatus.delivered,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildFAB(BuildContext context, bool isDesktop) {
    return CramaButton(
      label: isDesktop ? 'NEW ORDER' : '',
      icon: Icons.add_rounded,
      onPressed: () {},
      type: CramaButtonType.primary,
      isPill: true,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 20.0 : 16.0,
        vertical: isDesktop ? 20.0 : 16.0,
      ),
    );
  }
}
