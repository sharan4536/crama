import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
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
            EditorialHeader(
              eyebrow: context.tr('The daily edit'),
              title: context.tr('A well-crafted day.'),
              subtitle: context.tr(
                'Welcome back. Here’s your studio at a glance.',
              ),
            ),
            const SizedBox(height: 28),
            _hero(context, wide),
            const SizedBox(height: 12),
            Text(
              context.tr(
                'Financial totals in {currency}. Reports show each currency separately.',
                {'currency': repository.currency},
              ),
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
                      context.tr('TOTAL COLLECTED'),
                      formatMoney(collected, currency: repository.currency),
                      context.tr('Payments received across commissions'),
                      Icons.north_east_rounded,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      context.tr('ACTIVE ORDERS'),
                      '${active.length}',
                      context.tr('{count} ready for pickup', {
                        'count':
                            '${active.where((order) => order.stage == OrderStage.ready).length}',
                      }),
                      Icons.checkroom_outlined,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      context.tr('YOUR CUSTOMERS'),
                      '${repository.customers.length}',
                      context.tr('Relationships, beautifully kept'),
                      Icons.people_outline_rounded,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                    _metric(
                      context,
                      context.tr('OUTSTANDING'),
                      formatMoney(outstanding, currency: repository.currency),
                      context.tr('Balance across active commissions'),
                      Icons.layers_outlined,
                      (box.maxWidth - (columns - 1) * 14) / columns,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),
            EditorialSectionTitle(
              context.tr('Make room for what’s next'),
              trailing: Text(
                context.tr('QUICK ACTIONS'),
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
            Row(
              children: [
                const Expanded(child: Divider()),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.72,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      context.tr('THOUGHTFULLY MADE FOR YOUR STUDIO'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: context.isIndicLocale ? 0 : 1.4,
                        color: CramaColors.outline,
                      ),
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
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
                Text(
                  context.tr('A SPACE FOR YOUR CRAFT'),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: context.isIndicLocale ? 0 : 2,
                    color: CramaColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('Every detail,\nbeautifully in hand.'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: wide ? 42 : 32,
                    color: CramaColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr(
                    'From the first fitting to the final stitch.\nKeep your boutique moving with care.',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: CramaColors.primary,
                  ),
                ),
                const SizedBox(height: 18),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => context.go('/orders'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          context.tr('View your orders'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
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
            style: TextStyle(
              fontSize: 9,
              letterSpacing: context.isIndicLocale ? 0 : 1,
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
                      context.tr(item.$1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      context.tr(item.$2),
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
          context.tr('On the worktable'),
          trailing: TextButton(
            onPressed: () => context.go('/orders'),
            child: Text(
              context.tr('View all'),
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
        CramaCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (repository.orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(context.tr('Your first commission starts here.')),
                ),
              for (final order in repository.orders.take(3))
                InkWell(
                  onTap: () => context.push('/orders/${order.id}'),
                  child: _workRow(
                    repository.customer(order.customerId)?.initials ?? '?',
                    repository.customer(order.customerId)?.name ??
                        context.tr('Customer'),
                    '${order.itemName} · ${order.id}',
                    context.tr(order.stage.label),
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
        EditorialSectionTitle(context.tr('The studio notebook')),
        CramaCard(
          hasGlow: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EditorialBadge(
                context.tr('THE NEXT SEVEN DAYS'),
                color: CramaColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                upcoming == 1
                    ? context.tr('{count} commission needs your eye.', {
                        'count': '$upcoming',
                      })
                    : context.tr('{count} commissions need your eye.', {
                        'count': '$upcoming',
                      }),
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 14),
              Text(
                context.tr(
                  'Review upcoming delivery dates and move finished pieces to ready for pickup.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.7,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => context.go('/orders'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        context.tr('Review commissions'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
