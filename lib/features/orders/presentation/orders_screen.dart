import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_order_card.dart';
import '../../../shared/widgets/crama_button.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _query = '';
  OrderStage? _filter;
  @override
  Widget build(BuildContext context) {
    final repository = StudioScope.of(context);
    final orders = repository.orders
        .where(
          (order) =>
              (_filter == null || order.stage == _filter) &&
              '${order.id} ${order.itemName} ${repository.customer(order.customerId)?.name}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsets.all(box.maxWidth > 800 ? 36 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialHeader(
              eyebrow: context.tr('The workroom'),
              title: context.tr('Orders, in the making.'),
              subtitle: context.tr(
                'Every commission, from first fitting to final delivery.',
              ),
              action: CramaButton(
                label: context.tr('New order'),
                icon: Icons.add_rounded,
                onPressed: () => context.push('/orders/new'),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('orders-search'),
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: context.tr('Search orders, clients, or items...'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(context.tr('All orders')),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                for (final stage in OrderStage.values)
                  ChoiceChip(
                    label: Text(context.tr(stage.label)),
                    selected: _filter == stage,
                    onSelected: (_) => setState(() => _filter = stage),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            if (repository.drafts.isNotEmpty) ...[
              EditorialSectionTitle(context.tr('Saved drafts')),
              for (final draft in repository.drafts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CramaCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_note_outlined,
                          color: CramaColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                repository
                                        .customer(draft.customerId ?? '')
                                        ?.name ??
                                    context.tr('New commission'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                context.tr('Draft · Step {step} of 4', {
                                  'step': '${draft.step + 1}',
                                }),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: CramaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push(
                            '/orders/new?draft=${Uri.encodeQueryComponent(draft.id)}',
                          ),
                          child: Text(context.tr('Resume')),
                        ),
                        IconButton(
                          tooltip: context.tr('Delete draft'),
                          onPressed: () => _deleteDraft(repository, draft.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
            EditorialSectionTitle(
              context.tr('Current commissions'),
              trailing: EditorialBadge(
                orders.length == 1
                    ? context.tr('{count} order', {'count': '${orders.length}'})
                    : context.tr('{count} orders', {
                        'count': '${orders.length}',
                      }),
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            if (orders.isEmpty)
              CramaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('No orders found.'),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr(
                        'Try another search or start a new commission.',
                      ),
                    ),
                  ],
                ),
              ),
            for (final order in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CramaOrderCard(
                  orderId: order.id,
                  currency: order.currency,
                  customerName:
                      repository.customer(order.customerId)?.name ??
                      context.tr('Unknown customer'),
                  itemDescription: order.itemName,
                  date: formatDate(order.dueDate),
                  total: order.totalCents / 100,
                  balance: order.balanceCents / 100,
                  progressPercent: order.stage == OrderStage.inProgress
                      ? .25
                      : order.stage == OrderStage.cancelled
                      ? 0
                      : 1,
                  progressLabel: context.tr(order.stage.label),
                  status: switch (order.stage) {
                    OrderStage.inProgress => OrderStatus.inProgress,
                    OrderStage.ready => OrderStatus.ready,
                    OrderStage.delivered => OrderStatus.delivered,
                    OrderStage.cancelled => OrderStatus.cancelled,
                  },
                  onTap: () => context.push('/orders/${order.id}'),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteDraft(BusinessRepository repository, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Delete this draft?')),
        content: Text(context.tr('The unfinished commission will be removed.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Keep draft')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Delete draft')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await repository.deleteDraft(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('The draft could not be deleted. Please try again.'),
            ),
          ),
        );
      }
    }
  }
}
