import 'package:flutter/material.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/measurement_studio.dart';

/// Viewing a customer never changes measurements or creates a network write.
class CustomerMeasurementsView extends StatefulWidget {
  final Customer customer;
  final List<StudioOrder> orders;
  final List<Garment> catalog;
  const CustomerMeasurementsView({
    super.key,
    required this.customer,
    required this.orders,
    required this.catalog,
  });
  @override
  State<CustomerMeasurementsView> createState() =>
      _CustomerMeasurementsViewState();
}

class _CustomerMeasurementsViewState extends State<CustomerMeasurementsView> {
  final _controllers = <String, TextEditingController>{};
  bool _cm = false;
  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant CustomerMeasurementsView old) {
    super.didUpdateWidget(old);
    _sync();
  }

  String format(double value) =>
      value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  void _sync() {
    for (final e in widget.customer.measurements.entries) {
      final controller = _controllers.putIfAbsent(
        e.key,
        () => TextEditingController(),
      );
      final text = format(e.value * (_cm ? 2.54 : 1));
      if (controller.text != text) controller.text = text;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.customer.measurements;
    final matching =
        widget.orders
            .where(
              (o) =>
                  o.customerId == widget.customer.id &&
                  o.measurements.length == values.length &&
                  values.entries.every((e) => o.measurements[e.key] == e.value),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final order = matching.firstOrNull;
    final source =
        order?.garmentSpecs.firstOrNull ??
        widget.catalog.where((g) => g.id == order?.garmentId).firstOrNull;
    final hasComponents = values.keys.any(
      (k) => widget.catalog.any((g) => k.startsWith('${g.id}_')),
    );
    final garment = Garment(
      id: source?.id ?? 'saved-customer-measurements',
      name: source?.name ?? context.tr('Saved measurements'),
      category: source?.category ?? context.tr('Customer'),
      description: context.tr('Saved customer measurements'),
      priceCents: 0,
      recipe: source?.recipe ?? (hasComponents ? 'set' : 'unsupported'),
      requiredMeasurements: values.keys.toList(),
      labels: {
        for (final k in values.keys)
          k: source?.label(k) ?? measurementLabels[k] ?? k,
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (order != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              context.tr('{item} · {id} · recorded {date}', {
                'item': order.itemName,
                'id': order.id,
                'date': formatDate(order.createdAt),
              }),
              style: const TextStyle(
                fontSize: 12,
                color: CramaColors.onSurfaceVariant,
              ),
            ),
          ),
        MeasurementStudio(
          key: ValueKey('saved-map-${widget.customer.id}'),
          garment: garment,
          controllers: _controllers,
          readOnly: true,
          keyPrefix: 'customer-measurement',
          centimetres: _cm,
          onChanged: () {},
          onUnitChanged: (v) => setState(() {
            _cm = v;
            _sync();
          }),
        ),
      ],
    );
  }
}
