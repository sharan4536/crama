import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';

String reportCsv(List<List<Object>> rows) => rows
    .map(
      (row) => row
          .map((value) {
            var cell = value.toString();
            if (RegExp(r'^[=+\-@\t\r]').hasMatch(cell)) cell = "'$cell";
            return '"${cell.replaceAll('"', '""')}"';
          })
          .join(','),
    )
    .join('\r\n');

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _days = 30;
  String? _selectedCurrency;
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), now = DateTime.now();
    final currencies = {
      repo.currency,
      ...repo.orders.map((o) => o.currency),
      ...repo.records('expenses').map((e) => e['currency'] as String),
    };
    final selectedCurrency = currencies.contains(_selectedCurrency)
        ? _selectedCurrency!
        : repo.currency;
    final from = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: _days - 1));
    final orders = repo.orders
        .where(
          (o) =>
              o.currency == selectedCurrency &&
              (_days == 0 || !o.createdAt.isBefore(from)),
        )
        .toList();
    final active = orders
        .where((o) => o.stage != OrderStage.cancelled)
        .toList();
    final quoted = active.fold(0, (n, o) => n + o.totalCents),
        received = active.fold(0, (n, o) => n + o.netPaidCents);
    final overdue = active
        .where(
          (o) =>
              [OrderStage.inProgress, OrderStage.ready].contains(o.stage) &&
              o.dueDate.isBefore(DateTime(now.year, now.month, now.day)),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Reports & analytics'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditorialHeader(
                  eyebrow: context.tr('Studio performance'),
                  title: context.tr('A clear view of your work.'),
                  subtitle: context.tr(
                    'Reports built from your saved studio records.',
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    DropdownButton<String>(
                      value: selectedCurrency,
                      items: currencies
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCurrency = v),
                    ),
                    for (final d in [7, 30, 0])
                      ChoiceChip(
                        label: Text(
                          d == 0
                              ? context.tr('All time')
                              : context.tr('Last {days} days', {'days': '$d'}),
                        ),
                        selected: _days == d,
                        onSelected: (_) => setState(() => _days = d),
                      ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy),
                      label: Text(context.tr('Copy report CSV')),
                      onPressed: () async {
                        final csv = reportCsv([
                          [
                            'Order',
                            'Customer',
                            'Created',
                            'Due',
                            'Stage',
                            'Currency',
                            'Quoted',
                            'Received to date',
                            'Balance',
                          ],
                          for (final o in orders)
                            [
                              o.id,
                              repo.customer(o.customerId)?.name ?? '',
                              o.createdAt.toIso8601String(),
                              o.dueDate.toIso8601String(),
                              o.stage.label,
                              o.currency,
                              (o.totalCents / 100).toStringAsFixed(2),
                              (o.netPaidCents / 100).toStringAsFixed(2),
                              (o.balanceCents / 100).toStringAsFixed(2),
                            ],
                        ]);
                        await Clipboard.setData(ClipboardData(text: csv));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr(
                                  'Report CSV copied. Paste it into a spreadsheet.',
                                ),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    context.tr(
                      'The period filters order creation dates. Received amounts include all payments recorded against those orders to date; this is not a cash-flow or tax report. Cancelled orders are excluded from totals.',
                    ),
                  ),
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _metric(context, context.tr('Orders'), '${orders.length}'),
                    _metric(
                      context,
                      context.tr('Quoted value'),
                      formatMoney(quoted, currency: selectedCurrency),
                    ),
                    _metric(
                      context,
                      context.tr('Received to date'),
                      formatMoney(received, currency: selectedCurrency),
                    ),
                    _metric(
                      context,
                      context.tr('Outstanding'),
                      formatMoney(
                        quoted - received,
                        currency: selectedCurrency,
                      ),
                    ),
                    _metric(
                      context,
                      context.tr('Overdue orders'),
                      '${overdue.length}',
                    ),
                    _metric(
                      context,
                      context.tr('Low-stock materials'),
                      '${repo.materials.where((m) => !m.archived && m.lowStock).length}',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr('Order stages'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      for (final stage in OrderStage.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${context.tr(stage.label)}: ${orders.where((o) => o.stage == stage).length}',
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: orders.isEmpty
                                    ? 0
                                    : orders
                                              .where((o) => o.stage == stage)
                                              .length /
                                          orders.length,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('Overdue orders'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (overdue.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.tr('No overdue active orders for this period.'),
                    ),
                  ),
                for (final o in overdue)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${o.id} · ${repo.customer(o.customerId)?.name ?? ''}',
                    ),
                    subtitle: Text(
                      context.tr('Due {date} · {amount} outstanding', {
                        'date': formatDate(o.dueDate),
                        'amount': formatMoney(
                          o.balanceCents,
                          currency: o.currency,
                        ),
                      }),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        context.push('/orders/${Uri.encodeComponent(o.id)}'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) => SizedBox(
    width: 230,
    child: CramaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    ),
  );
}
