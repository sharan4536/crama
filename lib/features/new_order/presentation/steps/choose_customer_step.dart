import 'package:flutter/material.dart';
import '../../../../core/data/business_models.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';
import '../../../../shared/widgets/editorial.dart';

class ChooseCustomerStep extends StatefulWidget {
  final List<Customer> customers;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onAddCustomer;
  const ChooseCustomerStep({
    super.key,
    required this.customers,
    required this.selectedId,
    required this.onSelected,
    required this.onAddCustomer,
  });
  @override
  State<ChooseCustomerStep> createState() => _ChooseCustomerStepState();
}

class _ChooseCustomerStepState extends State<ChooseCustomerStep> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final customers = widget.customers
        .where(
          (item) => '${item.name} ${item.phone} ${item.email}'
              .toLowerCase()
              .contains(_query.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialHeader(
          eyebrow: 'Start with a person',
          title: 'Who are we creating for?',
          subtitle: 'Choose a customer or add someone new.',
        ),
        const SizedBox(height: 24),
        TextField(
          key: const Key('customer-search'),
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search by name, phone or email',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: widget.onAddCustomer,
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('New customer'),
        ),
        const SizedBox(height: 20),
        if (customers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No customers match your search.'),
          ),
        for (final customer in customers)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CramaCard(
              hasGlow: widget.selectedId == customer.id,
              padding: const EdgeInsets.all(18),
              onTap: () => widget.onSelected(customer.id),
              child: Row(
                children: [
                  InitialsAvatar(customer.initials),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        if (customer.phone.isNotEmpty)
                          Text(
                            customer.phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CramaColors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    widget.selectedId == customer.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: CramaColors.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
