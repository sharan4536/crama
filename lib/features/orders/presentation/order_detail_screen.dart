import 'package:flutter/material.dart';
import '../../../core/data/fabric_estimator.dart';
import '../../garments/presentation/fabric_planner.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import '../../finance/presentation/integration_screens.dart'
    show createPaymentLink;

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _busy = false;
  String? _error;
  Future<void> _changeStage(
    BusinessRepository repository,
    OrderStage stage,
  ) async {
    if (stage == OrderStage.cancelled) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.tr('Cancel this commission?')),
          content: Text(
            context.tr(
              'The order and any payments already recorded will remain in your records.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.tr('Keep order')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.tr('Cancel order')),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.changeOrderStage(widget.orderId, stage);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'The order could not be updated. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = StudioScope.of(context);
    final order = repository.order(widget.orderId);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Back to orders'),
          onPressed: () => context.go('/orders'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.orderId, style: const TextStyle(fontSize: 14)),
      ),
      body: order == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('This order is not available.')),
                  TextButton(
                    onPressed: () => context.go('/orders'),
                    child: Text(context.tr('Back to orders')),
                  ),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EditorialHeader(
                        eyebrow: order.id,
                        title: order.itemName,
                        subtitle:
                            repository.customer(order.customerId)?.name ??
                            context.tr('Customer unavailable'),
                        action: EditorialBadge(
                          context.tr(order.stage.label),
                          color: order.stage == OrderStage.cancelled
                              ? CramaColors.error
                              : CramaColors.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Text(
                            context.tr(_error!),
                            style: const TextStyle(color: CramaColors.error),
                          ),
                        ),
                      CramaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('The commission'),
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            const SizedBox(height: 18),
                            _line(
                              context.tr('Quoted price'),
                              formatMoney(
                                order.priceCents,
                                currency: order.currency,
                              ),
                            ),
                            _line(
                              context.tr('Received'),
                              formatMoney(
                                order.netPaidCents,
                                currency: order.currency,
                              ),
                            ),
                            _line(
                              context.tr('Outstanding'),
                              formatMoney(
                                order.balanceCents,
                                currency: order.currency,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(),
                            ),
                            if (order.creditedCents > 0)
                              _line(
                                context.tr('Credits'),
                                formatMoney(
                                  order.creditedCents,
                                  currency: order.currency,
                                ),
                              ),
                            if (order.refundedCents > 0)
                              _line(
                                context.tr('Refunds'),
                                formatMoney(
                                  order.refundedCents,
                                  currency: order.currency,
                                ),
                              ),
                            TextButton(
                              onPressed: () => context.push('/billing'),
                              child: Text(context.tr('Invoices & credits')),
                            ),
                            if (repository.canManageStock &&
                                order.stage != OrderStage.cancelled &&
                                (order.balanceCents > 0 ||
                                    order.activeCheckoutId != null))
                              TextButton(
                                onPressed: () => createPaymentLink(
                                  context,
                                  repository,
                                  order.id,
                                ),
                                child: Text(
                                  order.activeCheckoutId == null
                                      ? context.tr('Create payment link')
                                      : context.tr(
                                          'Manage active payment link',
                                        ),
                                ),
                              ),
                            _line(
                              context.tr('Delivery date'),
                              formatDate(order.dueDate),
                            ),
                            _line(
                              context.tr('Created'),
                              formatDate(order.createdAt),
                            ),
                            if (order.balanceCents > 0 &&
                                repository.canManageStock &&
                                order.activeCheckoutId == null &&
                                order.stage != OrderStage.cancelled) ...[
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => showDialog<void>(
                                        context: context,
                                        builder: (_) => _PaymentDialog(
                                          repository: repository,
                                          orderId: order.id,
                                        ),
                                      ),
                                icon: const Icon(
                                  Icons.payments_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  context.tr('Record payment received'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (order.measurements.isNotEmpty) ...[
                        EditorialSectionTitle(
                          context.tr('Measurements · inches'),
                        ),
                        CramaCard(
                          child: Wrap(
                            spacing: 30,
                            runSpacing: 18,
                            children: [
                              for (final entry in order.measurements.entries)
                                SizedBox(
                                  width: 140,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (order.garmentSpecs.firstOrNull?.label(
                                                  entry.key,
                                                ) ??
                                                measurementLabels[entry.key] ??
                                                entry.key)
                                            .split(' · ')
                                            .map(context.tr)
                                            .join(' · '),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: CramaColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        context.tr('{value} in', {
                                          'value': '${entry.value}',
                                        }),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.displaySmall,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (order.fabricOptions != null &&
                          order.garmentSpecs.isNotEmpty)
                        _savedFabricPlan(context, order),
                      if (order.notes.isNotEmpty) ...[
                        EditorialSectionTitle(context.tr('Atelier notes')),
                        CramaCard(
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(order.notes),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (allowedOrderStages(order.stage).isNotEmpty) ...[
                        EditorialSectionTitle(context.tr('Next steps')),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final stage in allowedOrderStages(order.stage))
                              OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () => _changeStage(repository, stage),
                                child: Text(
                                  context.tr(switch (stage) {
                                    OrderStage.ready => 'Mark ready for pickup',
                                    OrderStage.delivered => 'Mark delivered',
                                    OrderStage.inProgress =>
                                      'Return to workroom',
                                    OrderStage.cancelled => 'Cancel order',
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: CramaColors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}

class _PaymentDialog extends StatefulWidget {
  final BusinessRepository repository;
  final String orderId;
  const _PaymentDialog({required this.repository, required this.orderId});
  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _form = GlobalKey<FormState>();
  final _operationId = newRequestId();
  final _amount = TextEditingController();
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.recordPayment(
        widget.orderId,
        parseMoney(_amount.text)!,
        operationId: _operationId,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is BusinessException
              ? error.message
              : 'Payment could not be recorded. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(context.tr('Record payment received')),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(
                  'Record money you have already received. This does not charge the customer.',
                ),
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('payment-amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: context.tr('Amount received ({currency})', {
                    'currency':
                        widget.repository.order(widget.orderId)?.currency ??
                        'USD',
                  }),
                ),
                validator: (value) {
                  final amount = parseMoney(value ?? '');
                  return amount == null ||
                          amount <= 0 ||
                          amount >
                              (widget.repository
                                      .order(widget.orderId)
                                      ?.balanceCents ??
                                  0)
                      ? context.tr(
                          'Enter an amount within the outstanding balance.',
                        )
                      : null;
                },
              ),
              if (_error != null)
                Text(
                  context.tr(_error!),
                  style: const TextStyle(color: CramaColors.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(
            _saving ? context.tr('Recording…') : context.tr('Record payment'),
          ),
        ),
      ],
    ),
  );
}

Widget _savedFabricPlan(BuildContext context, StudioOrder order) {
  try {
    return FabricEstimateView(
      plan: estimateFabric(
        order.garmentSpecs.first,
        order.measurements,
        order.fabricOptions!,
        order.garmentSpecs,
      ),
    );
  } on FormatException catch (e) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        context.tr('Material plan needs tailor review: {message}', {
          'message': e.message,
        }),
      ),
    );
  }
}
