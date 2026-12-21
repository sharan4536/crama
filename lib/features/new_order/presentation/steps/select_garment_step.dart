import 'package:flutter/material.dart';
import '../../../../core/data/business_models.dart';
import '../../../../core/l10n/crama_l10n.dart';
import '../../../../core/theme/crama_colors.dart';
import '../../../../shared/widgets/crama_card.dart';
import '../../../../shared/widgets/editorial.dart';

class SelectGarmentStep extends StatefulWidget {
  final String? selectedId;
  final List<Garment> catalog;
  final ValueChanged<String> onSelected;
  const SelectGarmentStep({
    super.key,
    this.selectedId,
    this.catalog = garmentCatalog,
    required this.onSelected,
  });
  @override
  State<SelectGarmentStep> createState() => _SelectGarmentStepState();
}

class _SelectGarmentStepState extends State<SelectGarmentStep> {
  String _category = '';
  String _query = '';
  @override
  void initState() {
    super.initState();
    _category =
        widget.catalog
            .where((item) => item.id == widget.selectedId)
            .firstOrNull
            ?.category ??
        widget.catalog.first.category;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditorialHeader(
          eyebrow: context.tr('Choose the foundation'),
          title: context.tr('A piece, with possibility.'),
          subtitle: context.tr(
            'Select a garment. You can adjust the quoted price at review.',
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          decoration: InputDecoration(
            labelText: context.tr('Find a garment or variant'),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final category
                in widget.catalog
                    .where((g) => !g.archived)
                    .map((item) => item.category)
                    .toSet())
              ChoiceChip(
                label: Text(category),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 24),
        for (final garment in widget.catalog.where(
          (item) =>
              !item.archived &&
              item.category == _category &&
              '${item.name} ${item.variants.join(' ')}'.toLowerCase().contains(
                _query.toLowerCase(),
              ),
        ))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: CramaCard(
              onTap: () => widget.onSelected(garment.id),
              hasGlow: widget.selectedId == garment.id,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.checkroom_outlined,
                    color: CramaColors.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          garment.name,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          garment.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: CramaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          garment.priceCents == 0
                              ? context.tr('Quote stitching charge at review')
                              : context.tr('{currency} reference · {amount}', {
                                  'currency': garment.currency ?? 'USD',
                                  'amount': formatMoney(
                                    garment.priceCents,
                                    currency: garment.currency ?? 'USD',
                                  ),
                                }),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    widget.selectedId == garment.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: CramaColors.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
