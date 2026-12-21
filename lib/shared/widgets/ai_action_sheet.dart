import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/crama_l10n.dart';
import '../../core/theme/crama_colors.dart';
import 'editorial.dart';
import '../../features/crm/presentation/customer_form_dialog.dart';

class AIActionSheet extends StatelessWidget {
  const AIActionSheet({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('CRAMA Intelligence'),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: context.isIndicLocale ? 0 : 1.2,
                    fontWeight: FontWeight.w600,
                    color: CramaColors.primary,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr('Close'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('A little help. A lot of possibility.'),
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('Choose a starting point for your studio.'),
            style: const TextStyle(
              color: CramaColors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth > 500 ? 4 : 2;
              final actions = <(IconData, String)>[
                (Icons.point_of_sale_outlined, 'Quick Sale'),
                (Icons.add_rounded, 'Create Order'),
                (Icons.receipt_long_outlined, 'Generate Invoice'),
                (Icons.mic_none_rounded, 'Voice Billing'),
                (Icons.document_scanner_outlined, 'Scan Bill'),
                (Icons.center_focus_strong_outlined, 'Scan Design'),
                (Icons.person_add_outlined, 'Add Customer'),
                (Icons.chat_bubble_outline_rounded, 'Ask AI'),
              ];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final action in actions)
                    SizedBox(
                      width: (box.maxWidth - (columns - 1) * 12) / columns,
                      child: Material(
                        color: action.$2 == 'Ask AI'
                            ? CramaColors.primaryContainer
                            : CramaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: action.$2 == 'Ask AI'
                              ? () {
                                  Navigator.of(context).pop();
                                  context.push('/ai');
                                }
                              : action.$2 == 'Quick Sale'
                              ? () {
                                  Navigator.of(context).pop();
                                  context.push('/pos');
                                }
                              : action.$2 == 'Create Order'
                              ? () {
                                  Navigator.of(context).pop();
                                  context.push('/orders/new');
                                }
                              : action.$2 == 'Add Customer'
                              ? () => Navigator.of(context).pop('add-customer')
                              : () {},
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  action.$1,
                                  size: 22,
                                  color: CramaColors.primary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  context.tr(action.$2),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          EditorialBadge(
            context.tr('Your studio companion'),
            color: CramaColors.primary,
          ),
        ],
      ),
    ),
  );
}

Future<void> showAIActionSheet(BuildContext context) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: CramaColors.surface,
    constraints: const BoxConstraints(maxWidth: 720),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: const AIActionSheet(),
    ),
  );
  if (action == 'add-customer' && context.mounted) {
    await showCustomerForm(context);
  }
}
