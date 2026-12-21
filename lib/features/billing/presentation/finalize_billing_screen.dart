import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/operation_form.dart';
import '../../finance/presentation/finance_forms.dart';
import '../../finance/presentation/financial_document.dart';
import '../../finance/presentation/integration_screens.dart';

class FinalizeBillingScreen extends StatefulWidget {
  const FinalizeBillingScreen({super.key});
  @override
  State<FinalizeBillingScreen> createState() => _FinalizeBillingScreenState();
}

class _FinalizeBillingScreenState extends State<FinalizeBillingScreen> {
  String _query = '';
  int _limit = 100;
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    final invoices =
        repo
            .records('invoices')
            .where(
              (i) => '${i['number']} ${i['orderId']} ${i['customer']['name']}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
            )
            .toList()
          ..sort((a, b) => (b['issuedAt'] as String).compareTo(a['issuedAt']));
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Invoices & credits'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              eyebrow: context.tr('A considered close'),
              title: context.tr('Invoices that keep their history.'),
              subtitle: context.tr(
                'Issue an order-linked invoice, print or share its PDF, and record credits with a reason.',
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (repo.canManageStock)
                  FilledButton.icon(
                    onPressed: () => _issueInvoice(context, repo),
                    icon: const Icon(Icons.add),
                    label: Text(context.tr('Issue invoice')),
                  ),
                OutlinedButton(
                  onPressed: () => context.push('/finance-settings'),
                  child: Text(context.tr('Country, currency & tax')),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                labelText: context.tr(
                  'Search invoices by number, order or customer',
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            if (invoices.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.tr(
                    'No invoices match this view. Create an order and set your business name and address to begin.',
                  ),
                ),
              ),
            for (final invoice in invoices.take(_limit))
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice['number'],
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${invoice['customer']['name']} · ${invoice['orderId']}',
                      ),
                      Text(
                        context.tr('Issued {date}', {
                          'date': invoice['issuedAt']
                              .toString()
                              .split('T')
                              .first,
                        }),
                      ),
                      Text(
                        context.tr('Original total: {amount}', {
                          'amount': formatMoney(
                            invoice['totalCents'],
                            currency: invoice['currency'],
                          ),
                        }),
                      ),
                      Text(
                        '${context.tr('Credits: {amount}', {'amount': formatMoney(invoice['creditedCents'] ?? 0, currency: invoice['currency'])})} · ${context.tr('Refunds: {amount}', {'amount': formatMoney(invoice['refundedCents'] ?? 0, currency: invoice['currency'])})}',
                      ),
                      Text(
                        context.tr('Current order balance: {amount}', {
                          'amount': formatMoney(
                            repo.order(invoice['orderId'])?.balanceCents ?? 0,
                            currency: invoice['currency'],
                          ),
                        }),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => openFinancialDocument(
                              context,
                              'invoice',
                              invoice,
                            ),
                            child: Text(context.tr('Invoice PDF')),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.push('/orders/${invoice['orderId']}'),
                            child: Text(context.tr('Open order')),
                          ),
                          if (repo.canManageStock &&
                              (invoice['creditedCents'] ?? 0) <
                                  invoice['totalCents'])
                            TextButton(
                              onPressed: () =>
                                  _creditForm(context, repo, invoice),
                              child: Text(context.tr('Record credit / refund')),
                            ),
                          if (repo.canManageStock &&
                              (repo.order(invoice['orderId'])?.balanceCents ??
                                      0) >
                                  0)
                            TextButton(
                              onPressed: () => createPaymentLink(
                                context,
                                repo,
                                invoice['orderId'],
                              ),
                              child: Text(context.tr('Create payment link')),
                            ),
                        ],
                      ),
                      for (final credit
                          in repo
                              .records('credits')
                              .where((c) => c['invoiceId'] == invoice['id']))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            context.tr('Credit · {amount}', {
                              'amount': formatMoney(
                                credit['amountCents'],
                                currency: credit['currency'],
                              ),
                            }),
                          ),
                          subtitle: Text(credit['reason']),
                          trailing: IconButton(
                            tooltip: context.tr('Credit note PDF'),
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            onPressed: () => openFinancialDocument(
                              context,
                              'credit',
                              credit,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (invoices.length > _limit)
              TextButton(
                onPressed: () => setState(() => _limit += 100),
                child: Text(context.tr('Show more invoices')),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _issueInvoice(
  BuildContext context,
  BusinessRepository repo,
) async {
  final orders = repo.orders
      .where(
        (o) =>
            o.stage != OrderStage.cancelled &&
            !repo.records('invoices').any((i) => i['orderId'] == o.id),
      )
      .toList();
  if (orders.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('There are no uninvoiced active orders.')),
      ),
    );
    return;
  }
  await showOperationForm(
    context,
    title: 'Issue invoice',
    button: 'Issue invoice',
    help:
        'Issuing freezes the seller, customer and tax details. The order’s agreed total stays the same; configured tax is included in that total. Corrections are recorded as credit notes.',
    fields: [
      OperationField(
        'orderId',
        'Order',
        value: orders.first.id,
        choices: {
          for (final o in orders)
            o.id:
                '${o.id} · ${repo.customer(o.customerId)?.name ?? ''} · ${formatMoney(o.priceCents, currency: o.currency)}',
        },
      ),
      const OperationField(
        'billingAddress',
        'Customer billing address',
        required: true,
        multiline: true,
        maxLength: 1000,
      ),
      const OperationField(
        'buyerTaxId',
        'Customer tax identifier (optional)',
        maxLength: 80,
      ),
      const OperationField(
        'itemTaxCode',
        'Item / service tax code (optional)',
        maxLength: 80,
      ),
    ],
    save: (v) async {
      await repo.businessAction('POST', 'invoices', v);
    },
  );
}

Future<void> _creditForm(
  BuildContext context,
  BusinessRepository repo,
  Map<String, dynamic> invoice,
) async {
  final requestId = newRequestId(), currency = invoice['currency'] as String;
  await showOperationForm(
    context,
    title: 'Record credit / refund',
    button: 'Record credit',
    help: context.tr(
      'Credit reduces the amount collectible on this invoice. Refund means money you have already returned outside CRAMA. No money is sent by this action. Uncredited total: {amount}.',
      {
        'amount': formatMoney(
          invoice['totalCents'] - (invoice['creditedCents'] ?? 0),
          currency: currency,
        ),
      },
    ),
    fields: [
      OperationField(
        'amount',
        context.tr('Credit amount ({currency})', {'currency': currency}),
        validate: positiveAmount,
      ),
      OperationField(
        'refund',
        context.tr('Refund already paid ({currency})', {'currency': currency}),
        value: '0',
        validate: validAmount,
      ),
      const OperationField(
        'reference',
        'Refund payment reference',
        maxLength: 120,
      ),
      const OperationField(
        'reason',
        'Credit reason',
        required: true,
        multiline: true,
        maxLength: 1000,
      ),
    ],
    save: (v) async {
      await repo.businessAction('POST', 'credits', {
        ...v,
        'requestId': requestId,
        'invoiceId': invoice['id'],
        'amountCents': parseMoney(v['amount']!)!,
        'refundCents': parseMoney(v['refund']!)!,
      });
    },
  );
}
