import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import 'customer_measurements_view.dart';

class CustomerProfileScreen extends StatelessWidget {
  final String? customerId;
  const CustomerProfileScreen({super.key, this.customerId});
  @override
  Widget build(BuildContext context) {
    final repository = StudioScope.of(context);
    final customer = customerId == null
        ? repository.customers.firstOrNull
        : repository.customer(customerId!);
    final orders = repository.orders
        .where((value) => value.customerId == customer?.id)
        .toList();
    final balances = <String, int>{};
    for (final order in orders.where((o) => o.stage != OrderStage.cancelled)) {
      balances.update(
        order.currency,
        (v) => v + order.balanceCents,
        ifAbsent: () => order.balanceCents,
      );
    }
    final balanceText = balances.entries
        .map((e) => formatMoney(e.value, currency: e.key))
        .join(' / ');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Back to customers'),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/customers'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          context.tr('Customer profile'),
          style: const TextStyle(fontSize: 14),
        ),
      ),
      body: customer == null
          ? Center(child: Text(context.tr('Customer not found.')))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InitialsAvatar(customer.initials, size: 64),
                      const SizedBox(height: 20),
                      EditorialHeader(
                        eyebrow: context.tr('The customer edit'),
                        title: customer.name,
                        subtitle: [
                          customer.phone,
                          customer.email,
                        ].where((value) => value.isNotEmpty).join(' · '),
                      ),
                      const SizedBox(height: 24),
                      if (customer.phone.isNotEmpty ||
                          customer.email.isNotEmpty) ...[
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: [
                                  customer.name,
                                  customer.phone,
                                  customer.email,
                                ].where((value) => value.isNotEmpty).join('\n'),
                              ),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr('Contact details copied.'),
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.copy_outlined, size: 16),
                          label: Text(context.tr('Copy contact details')),
                        ),
                        const SizedBox(height: 24),
                      ],
                      CramaCard(
                        child: Wrap(
                          spacing: 48,
                          runSpacing: 24,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('COMMISSIONS'),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${orders.length}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displayMedium,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('OUTSTANDING BALANCE'),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: CramaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  balanceText.isEmpty
                                      ? formatMoney(
                                          0,
                                          currency: repository.currency,
                                        )
                                      : balanceText,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displayMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      EditorialSectionTitle(context.tr('Latest measurements')),
                      if (customer.measurements.isEmpty)
                        CramaCard(
                          child: Text(
                            context.tr(
                              'Measurements will appear here after the first measured commission.',
                            ),
                          ),
                        )
                      else
                        CustomerMeasurementsView(
                          key: ValueKey('customer-measurements-${customer.id}'),
                          customer: customer,
                          orders: orders,
                          catalog: repository.garments,
                        ),
                      const SizedBox(height: 28),
                      EditorialSectionTitle(context.tr('Order history')),
                      if (orders.isEmpty)
                        CramaCard(
                          child: Text(context.tr('No commissions yet.')),
                        ),
                      for (final order in orders)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CramaCard(
                            onTap: () => context.push('/orders/${order.id}'),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.itemName,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.displaySmall,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${order.id} · ${formatDate(order.dueDate)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: CramaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                EditorialBadge(context.tr(order.stage.label)),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
