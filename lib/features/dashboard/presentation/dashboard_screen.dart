import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/theme/crama_typography.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth > 800;
      final repository = StudioScope.of(context);
      final active = repository.orders
          .where(
            (order) =>
                order.stage == OrderStage.inProgress ||
                order.stage == OrderStage.ready,
          )
          .toList();
      final collected = repository.orders
          .where((o) => o.currency == repository.currency)
          .fold<int>(0, (sum, order) => sum + order.netPaidCents);
      final outstanding = active
          .where((o) => o.currency == repository.currency)
          .fold<int>(0, (sum, order) => sum + order.balanceCents);
      return SingleChildScrollView(
        padding: EdgeInsets.all(wide ? 36 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EditorialHeader(
              eyebrow: 'The daily edit',
              title: 'A well-crafted day.',
              subtitle: 'Welcome back. Here’s your studio at a glance.',
            ),
            const SizedBox(height: 28),
            _hero(context, wide),
            const SizedBox(height: 12),
            Text(
              'Financial totals in ${repository.currency}. Reports show each currency separately.',
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth > 700 ? 4 : 2;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _metric(
                      context,
                      'TOTAL COLLECTED',
                      formatMoney(collected, currency: repository.currency),
                      'Payments received across commissions',
                      Icons.north_east_rounded,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      'ACTIVE ORDERS',
                      '${active.length}',
                      '${active.where((order) => order.stage == OrderStage.ready).length} ready for pickup',
                      Icons.checkroom_outlined,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      'YOUR CUSTOMERS',
                      '${repository.customers.length}',
                      'Relationships, beautifully kept',
                      Icons.people_outline_rounded,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      'OUTSTANDING',
                      formatMoney(outstanding, currency: repository.currency),
                      'Balance across active commissions',
                      Icons.layers_outlined,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),
            EditorialSectionTitle(
              'Make room for what’s next',
              trailing: Text(
                'QUICK ACTIONS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CramaColors.outline,
                  fontSize: 9,
                ),
              ),
            ),
            _actions(context),
            const SizedBox(height: 32),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: _orders(context)),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: _note(context)),
                ],
              )
            else ...[
              _orders(context),
              const SizedBox(height: 24),
              _note(context),
            ],
            const SizedBox(height: 28),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'THOUGHTFULLY MADE FOR YOUR STUDIO',
                    style: TextStyle(
                      fontSize: 8,
                      letterSpacing: 1.4,
                      color: CramaColors.outline,
                    ),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );

  Widget _hero(BuildContext context, bool wide) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: CramaColors.primaryContainer.withValues(alpha: .65),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(wide ? 32 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A SPACE FOR YOUR CRAFT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: CramaColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Every detail,\nbeautifully in hand.',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: wide ? 42 : 32,
                    color: CramaColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'From the first fitting to the final stitch.\nKeep your boutique moving with care.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: CramaColors.primary,
                  ),
                ),
                const SizedBox(height: 18),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => context.go('/orders'),
                  icon: const Text(
                    'View your orders',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  label: const Icon(Icons.arrow_forward_rounded, size: 16),
                ),
              ],
            ),
          ),
        ),
        if (wide)
          const SizedBox(width: 250, height: 270, child: AtelierIllustration()),
      ],
    ),
  );

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    String caption,
    IconData icon,
    double width,
  ) => SizedBox(
    width: width,
    child: CramaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1,
              color: CramaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontFamily: CramaTypography.editorial,
              fontSize: 34,
              height: 1.1,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            caption,
            style: TextStyle(
              fontSize: 10,
              height: 1.5,
              color: label == "TODAY'S REVENUE"
                  ? CramaColors.tertiary
                  : CramaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _actions(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth > 700 ? 4 : 2;
      final items = <(String, String, IconData, VoidCallback)>[
        (
          'Quick Sale (POS)',
          'Ready-to-wear counter checkout',
          Icons.point_of_sale_rounded,
          () => context.push('/pos'),
        ),
        (
          'New Order',
          'Start something beautiful',
          Icons.add_rounded,
          () => context.push('/orders/new'),
        ),
        (
          'Update Stock',
          'Keep the shelves in order',
          Icons.inventory_2_outlined,
          () => context.go('/inventory'),
        ),
        (
          'Invoices',
          'The finishing touch',
          Icons.receipt_long_outlined,
          () => context.push('/billing'),
        ),
        (
          'Support',
          'A little helping hand',
          Icons.support_agent_outlined,
          () => context.go('/more'),
        ),
      ];
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final item in items)
            SizedBox(
              width: (box.maxWidth - (columns - 1) * 14) / columns,
              child: CramaCard(
                onTap: item.$4,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.$3, size: 22, color: CramaColors.primary),
                    const SizedBox(height: 16),
                    Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.$2,
                      style: const TextStyle(
                        fontSize: 10,
                        color: CramaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _orders(BuildContext context) {
    final repository = StudioScope.of(context);
    return Column(
      children: [
        EditorialSectionTitle(
          'On the worktable',
          trailing: TextButton(
            onPressed: () => context.go('/orders'),
            child: const Text('View all', style: TextStyle(fontSize: 11)),
          ),
        ),
        CramaCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (repository.orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Your first commission starts here.'),
                ),
              for (final order in repository.orders.take(3))
                InkWell(
                  onTap: () => context.push('/orders/${order.id}'),
                  child: _workRow(
                    repository.customer(order.customerId)?.initials ?? '?',
                    repository.customer(order.customerId)?.name ?? 'Customer',
                    '${order.itemName} · ${order.id}',
                    order.stage.label,
                    order.stage == OrderStage.ready
                        ? CramaColors.tertiary
                        : CramaColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _workRow(
    String initials,
    String name,
    String detail,
    String status,
    Color color,
  ) => Padding(
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        InitialsAvatar(initials, size: 36, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 10,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        EditorialBadge(status, color: color),
      ],
    ),
  );
  Widget _note(BuildContext context) {
    final repository = StudioScope.of(context);
    final now = DateTime.now();
    final upcoming = repository.orders
        .where(
          (order) =>
              (order.stage == OrderStage.inProgress ||
                  order.stage == OrderStage.ready) &&
              order.dueDate.isBefore(now.add(const Duration(days: 7))),
        )
        .length;
    return Column(
      children: [
        const EditorialSectionTitle('The studio notebook'),
        CramaCard(
          hasGlow: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EditorialBadge(
                'THE NEXT SEVEN DAYS',
                color: CramaColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                '$upcoming ${upcoming == 1 ? 'commission needs' : 'commissions need'} your eye.',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 14),
              const Text(
                'Review upcoming delivery dates and move finished pieces to ready for pickup.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.7,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              TextButton.icon(
                onPressed: () => context.go('/orders'),
                icon: const Text(
                  'Review commissions',
                  style: TextStyle(fontSize: 11),
                ),
                label: const Icon(Icons.arrow_forward_rounded, size: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
