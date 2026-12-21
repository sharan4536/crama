import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../analytics/presentation/analytics_screen.dart';
import 'finance_forms.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});
  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _query = '';
  int _limit = 100;
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    if (!repo.canManageStock) {
      return Scaffold(
        appBar: AppBar(title: const Text('Expenses')),
        body: const Center(
          child: Text('Expenses are available to the owner and managers.'),
        ),
      );
    }
    final rows =
        repo
            .records('expenses')
            .where(
              (e) =>
                  '${e['date']} ${e['category']} ${e['description']} ${e['vendor']}'
                      .toLowerCase()
                      .contains(_query.toLowerCase()),
            )
            .toList()
          ..sort((a, b) => (b['date'] as String).compareTo(a['date']));
    final totals = <String, int>{};
    for (final r in rows.where((r) => r['status'] != 'void')) {
      totals.update(
        r['currency'],
        (v) => v + r['amountCents'] as int,
        ifAbsent: () => r['amountCents'],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Business expenses')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EditorialHeader(
              eyebrow: 'Running your business',
              title: 'Every expense, accounted for.',
              subtitle:
                  'Keep receipts, categories and a history of corrections.',
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => expenseForm(context, repo),
                  icon: const Icon(Icons.add),
                  label: const Text('Record expense'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy expenses CSV'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: reportCsv([
                          [
                            'Date',
                            'Category',
                            'Vendor',
                            'Description',
                            'Currency',
                            'Amount',
                            'Reference',
                            'Status',
                          ],
                          for (final e in rows)
                            [
                              e['date'],
                              e['category'],
                              e['vendor'],
                              e['description'],
                              e['currency'],
                              ((e['amountCents'] as int) / 100).toStringAsFixed(
                                2,
                              ),
                              e['reference'],
                              e['status'],
                            ],
                        ]),
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Expenses CSV copied.')),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                labelText: 'Filter by date, category or vendor',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Recorded totals for this filter: ${totals.isEmpty ? 'No expenses' : totals.entries.map((e) => formatMoney(e.value, currency: e.key)).join(' / ')}',
            ),
            const Text(
              'Voided expenses are excluded. Payroll payments are tracked separately.',
            ),
            const SizedBox(height: 20),
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No recorded expenses match this filter.'),
              ),
            for (final r in rows.take(_limit))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r['description'],
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('${r['date']} · ${r['category']} · ${r['vendor']}'),
                      Text(
                        '${formatMoney(r['amountCents'], currency: r['currency'])} · ${r['status']}',
                      ),
                      if ((r['reference'] as String? ?? '').isNotEmpty)
                        Text('Reference: ${r['reference']}'),
                      if (r['voidReason'] != null)
                        Text('Void reason: ${r['voidReason']}'),
                      if (r['status'] != 'void')
                        TextButton(
                          onPressed: () => voidFinanceRecord(
                            context,
                            repo,
                            'expenses',
                            r['id'],
                          ),
                          child: const Text('Void with reason'),
                        ),
                    ],
                  ),
                ),
              ),
            if (rows.length > _limit)
              TextButton(
                onPressed: () => setState(() => _limit += 100),
                child: const Text('Show more records'),
              ),
          ],
        ),
      ),
    );
  }
}
