import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';

class UniversalSearchScreen extends StatefulWidget {
  const UniversalSearchScreen({super.key});
  @override
  State<UniversalSearchScreen> createState() => _UniversalSearchScreenState();
}

class _UniversalSearchScreenState extends State<UniversalSearchScreen> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), query = _query.trim().toLowerCase();
    final results = <({String title, String subtitle, String route})>[];
    if (query.isNotEmpty) {
      for (final c
          in repo.customers
              .where(
                (c) => '${c.name} ${c.phone} ${c.email}'.toLowerCase().contains(
                  query,
                ),
              )
              .take(30)) {
        results.add((
          title: c.name,
          subtitle: '${context.tr('Customer')} · ${c.phone}',
          route: '/customers/profile?id=${Uri.encodeQueryComponent(c.id)}',
        ));
      }
      for (final o
          in repo.orders
              .where(
                (o) =>
                    '${o.id} ${o.itemName} ${repo.customer(o.customerId)?.name ?? ''}'
                        .toLowerCase()
                        .contains(query),
              )
              .take(30)) {
        results.add((
          title: o.id,
          subtitle:
              '${o.itemName} · ${context.tr(o.stage.label)} · ${formatMoney(o.totalCents, currency: o.currency)}',
          route: '/orders/${Uri.encodeComponent(o.id)}',
        ));
      }
      for (final m
          in repo.materials
              .where(
                (m) =>
                    !m.archived &&
                    '${m.name} ${m.sku}'.toLowerCase().contains(query),
              )
              .take(30)) {
        results.add((
          title: m.name,
          subtitle: '${context.tr('Material')} · ${m.sku}',
          route: '/inventory?query=${Uri.encodeQueryComponent(m.name)}',
        ));
      }
      for (final s
          in repo.suppliers
              .where(
                (s) =>
                    !s.archived &&
                    '${s.name} ${s.email} ${s.phone}'.toLowerCase().contains(
                      query,
                    ),
              )
              .take(30)) {
        results.add((
          title: s.name,
          subtitle: '${context.tr('Supplier')} · ${s.phone}',
          route:
              '/inventory?suppliers=true&query=${Uri.encodeQueryComponent(s.name)}',
        ));
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Search your studio'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: TextField(
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    labelText: context.tr(
                      'Search customers, orders and materials',
                    ),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: query.isEmpty
                    ? Center(
                        child: Text(
                          context.tr(
                            'Search by name, phone, email, order number or material reference.',
                          ),
                        ),
                      )
                    : results.isEmpty
                    ? Center(child: Text(context.tr('No matching records.')))
                    : ListView.builder(
                        itemCount: results.length + 1,
                        itemBuilder: (context, index) {
                          if (index == results.length) {
                            return Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                context.tr(
                                  'Showing up to 30 results per category. Refine your search for more.',
                                ),
                              ),
                            );
                          }
                          final r = results[index];
                          return ListTile(
                            title: Text(r.title),
                            subtitle: Text(r.subtitle),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => r.route.startsWith('/inventory')
                                ? context.go(r.route)
                                : context.push(r.route),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
