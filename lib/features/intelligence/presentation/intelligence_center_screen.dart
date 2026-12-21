import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/editorial.dart';

class IntelligenceCenterScreen extends StatelessWidget {
  const IntelligenceCenterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), now = DateTime.now();
    final late = repo.orders
        .where(
          (o) =>
              [OrderStage.inProgress, OrderStage.ready].contains(o.stage) &&
              o.dueDate.isBefore(DateTime(now.year, now.month, now.day)),
        )
        .toList();
    final low = repo.materials.where((m) => !m.archived && m.lowStock).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Studio updates'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              eyebrow: context.tr('From your saved records'),
              title: context.tr('What needs your attention.'),
              subtitle: context.tr(
                'Current operational updates, without generated predictions.',
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.push('/ai'),
              child: Text(context.tr('Open Boutique Copilot')),
            ),
            Text(
              context.tr('Overdue active orders · {count}', {
                'count': '${late.length}',
              }),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (late.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(context.tr('No overdue active orders.')),
              ),
            for (final o in late)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${o.id} · ${repo.customer(o.customerId)?.name ?? ''}',
                ),
                subtitle: Text(
                  context.tr('Due {date} · {amount} outstanding', {
                    'date': formatDate(o.dueDate),
                    'amount': formatMoney(o.balanceCents, currency: o.currency),
                  }),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/orders/${o.id}'),
              ),
            const SizedBox(height: 24),
            Text(
              context.tr('Low-stock materials · {count}', {
                'count': '${low.length}',
              }),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (low.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(context.tr('No low-stock materials.')),
              ),
            for (final m in low)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.name),
                subtitle: Text(
                  context.tr(
                    'Available stock is at or below the reorder threshold.',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(
                  '/inventory?query=${Uri.encodeQueryComponent(m.name)}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
