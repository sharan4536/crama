import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import 'customer_form_dialog.dart';

class CustomersListScreen extends StatefulWidget {
  const CustomersListScreen({super.key});
  @override
  State<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends State<CustomersListScreen> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final repository = StudioScope.of(context);
    final customers = repository.customers
        .where(
          (value) => '${value.name} ${value.phone} ${value.email}'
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
              eyebrow: context.tr('The address book'),
              title: context.tr('Good relationships. Great craft.'),
              subtitle: context.tr(
                'A thoughtful home for the people behind every commission.',
              ),
              action: FilledButton.icon(
                onPressed: () => showCustomerForm(context),
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: Text(context.tr('New customer')),
              ),
            ),
            const SizedBox(height: 28),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: context.tr('Search customers...'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 28),
            EditorialSectionTitle(
              context.tr('Your customers'),
              trailing: EditorialBadge(
                context.tr('{count} customers', {
                  'count': '${customers.length}',
                }),
                color: CramaColors.onSurfaceVariant,
              ),
            ),
            if (customers.isEmpty)
              CramaCard(
                child: Text(
                  context.tr(
                    'No customers found. Add a customer or try a different search.',
                  ),
                ),
              ),
            for (final customer in customers)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CramaCard(
                  onTap: () => context.push(
                    '/customers/profile?id=${Uri.encodeQueryComponent(customer.id)}',
                  ),
                  child: Row(
                    children: [
                      InitialsAvatar(customer.initials, size: 48),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customer.name,
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            if (customer.phone.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                customer.phone,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CramaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              context.tr('{count} commissions', {
                                'count':
                                    '${repository.orders.where((order) => order.customerId == customer.id).length}',
                              }),
                              style: const TextStyle(
                                fontSize: 11,
                                color: CramaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
