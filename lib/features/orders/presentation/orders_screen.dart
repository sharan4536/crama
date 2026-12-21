import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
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
              eyebrow: 'The workroom',
              title: 'Orders, in the making.',
              subtitle:
                  'Every commission, from first fitting to final delivery.',
              action: CramaButton(
                label: 'New order',
                icon: Icons.add_rounded,
                onPressed: () => context.push('/orders/new'),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('orders-search'),
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search orders, clients, or items...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All orders'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                for (final stage in OrderStage.values)
                  ChoiceChip(
                    label: Text(stage.label),
                    selected: _filter == stage,
                    onSelected: (_) => setState(() => _filter = stage),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            if (repository.drafts.isNotEmpty) ...[
              const EditorialSectionTitle('Saved drafts'),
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
                                    'New commission',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Draft · Step ${draft.step + 1} of 4',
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
                          child: const Text('Resume'),
                        ),
                        IconButton(
                          tooltip: 'Delete draft',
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
              'Current commissions',
              trailing: EditorialBadge(
                '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            if (orders.isEmpty)
              CramaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No orders found.',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 10),
                    const Text('Try another search or start a new commission.'),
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
                      'Unknown customer',
                  itemDescription: order.itemName,
                  date: formatDate(order.dueDate),
                  total: order.totalCents / 100,
                  balance: order.balanceCents / 100,
                  progressPercent: order.stage == OrderStage.inProgress
                      ? .25
                      : order.stage == OrderStage.cancelled
                      ? 0
                      : 1,
                  progressLabel: order.stage.label,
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
        title: const Text('Delete this draft?'),
        content: const Text('The unfinished commission will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep draft'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete draft'),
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
          const SnackBar(
            content: Text('The draft could not be deleted. Please try again.'),
          ),
        );
      }
    }
  }
}
