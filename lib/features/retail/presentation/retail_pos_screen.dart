import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/finance_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import '../../finance/presentation/financial_document.dart';

class RetailPosScreen extends StatefulWidget {
  final int initialTab;
  const RetailPosScreen({super.key, this.initialTab = 0});
  @override
  State<RetailPosScreen> createState() => _RetailPosScreenState();
}

class _RetailPosScreenState extends State<RetailPosScreen> {
  late int _tab;
  final _search = TextEditingController();
  final _discount = TextEditingController();
  final _notes = TextEditingController();
  final _salesSearch = TextEditingController();
  final _cart = <String, int>{};
  String _category = 'All';
  String? _customerId;
  String _paymentMethod = 'cash';
  String _saleRequestId = newRequestId();
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _lastReceipt;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void dispose() {
    _search.dispose();
    _discount.dispose();
    _notes.dispose();
    _salesSearch.dispose();
    super.dispose();
  }

  void _addSku(Map<String, dynamic> sku) {
    final stock = sku['stockQty'] as int? ?? 0;
    final id = sku['id'] as String;
    final current = _cart[id] ?? 0;
    if (current >= stock) {
      setState(
        () => _error =
            'Only $stock in stock for ${sku['name']} (${sku['size']}).',
      );
      return;
    }
    setState(() {
      _error = null;
      _cart[id] = current + 1;
    });
  }

  void _onBarcodeSubmit(List<Map<String, dynamic>> skus, String raw) {
    final code = raw.trim().toUpperCase();
    if (code.isEmpty) return;
    final match = skus
        .where((s) => (s['skuCode'] as String).toUpperCase() == code)
        .firstOrNull;
    if (match != null) {
      _addSku(match);
      _search.clear();
    }
  }

  Future<void> _checkout(BusinessRepository repo) async {
    if (_busy || _cart.isEmpty) return;
    final discountText = _discount.text.trim();
    final discountCents = discountText.isEmpty ? 0 : parseMoney(discountText);
    if (discountCents == null) {
      setState(() => _error = 'Enter a valid discount amount.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await repo.businessAction('POST', 'retail_sales', {
        'requestId': _saleRequestId,
        'customerId': _customerId,
        'items': [
          for (final entry in _cart.entries)
            {'skuId': entry.key, 'qty': entry.value},
        ],
        'discountCents': discountCents,
        'paymentMethod': _paymentMethod,
        'notes': _notes.text.trim(),
      });
      if (!mounted) return;
      setState(() {
        _lastReceipt = result;
        _cart.clear();
        _discount.clear();
        _notes.clear();
        _customerId = null;
        _saleRequestId = newRequestId();
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'Sale could not be completed. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    final activeSkus =
        repo.records('retail_skus').where((s) => s['archived'] != true).toList()
          ..sort(
            (a, b) => (a['name'] as String).compareTo(b['name'] as String),
          );
    final categories = <String>{
      'All',
      for (final s in activeSkus) s['category'] as String,
    };
    final selectedCategory = categories.contains(_category) ? _category : 'All';
    final query = _search.text.trim().toLowerCase();
    final filteredSkus = activeSkus.where((s) {
      final matchesCategory =
          selectedCategory == 'All' || s['category'] == selectedCategory;
      final hay =
          '${s['skuCode']} ${s['name']} ${s['size']} ${s['color']} ${s['category']} ${s['brand'] ?? ''}'
              .toLowerCase();
      return matchesCategory && hay.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Retail POS & Returns')),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/inventory?tab=skus'),
            icon: const Icon(Icons.inventory_2_outlined, size: 18),
            label: Text(context.tr('Manage SKUs')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditorialHeader(
                  eyebrow: context.tr('Ready-to-wear counter'),
                  title: context.tr('Quick-sale POS, receipts & exchanges.'),
                  subtitle: context.tr(
                    'Scan or pick ready-made garments by size and color, print receipts, and process returns or exchanges.',
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ChoiceChip(
                      label: Text(context.tr('POS Checkout')),
                      selected: _tab == 0,
                      onSelected: (_) => setState(() => _tab = 0),
                    ),
                    ChoiceChip(
                      label: Text(
                        context.tr('Sales & Returns ({count})', {
                          'count': '${repo.records('retail_sales').length}',
                        }),
                      ),
                      selected: _tab == 1,
                      onSelected: (_) => setState(() => _tab = 1),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_tab == 0)
                  _buildCheckoutView(
                    context,
                    repo,
                    activeSkus,
                    filteredSkus,
                    categories,
                    selectedCategory,
                  )
                else
                  _buildSalesHistory(context, repo, activeSkus),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckoutView(
    BuildContext context,
    BusinessRepository repo,
    List<Map<String, dynamic>> activeSkus,
    List<Map<String, dynamic>> filteredSkus,
    Set<String> categories,
    String selectedCategory,
  ) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final catalogPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_lastReceipt != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: CramaCard(
              hasGlow: true,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Sale completed · {number}', {
                            'number': _lastReceipt!['receiptNumber'],
                          }),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${_lastReceipt!['customerName']} · ${formatMoney(_lastReceipt!['totalCents'] as int, currency: _lastReceipt!['currency'] as String)}',
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openFinancialDocument(
                      context,
                      'receipt',
                      _lastReceipt!,
                    ),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: Text(context.tr('Receipt PDF')),
                  ),
                ],
              ),
            ),
          ),
        TextField(
          key: const Key('pos-sku-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          onSubmitted: (v) => _onBarcodeSubmit(activeSkus, v),
          decoration: InputDecoration(
            labelText: context.tr(
              'Scan barcode / SKU or search by name, size, or color',
            ),
            prefixIcon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in categories)
              ChoiceChip(
                label: Text(cat == 'All' ? context.tr('All') : context.tr(cat)),
                selected: selectedCategory == cat,
                onSelected: (_) => setState(() => _category = cat),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (filteredSkus.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.tr(
                'No ready-to-wear SKUs match your search. Add SKUs under Inventory → Ready-to-Wear SKUs.',
              ),
            ),
          ),
        for (final sku in filteredSkus)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CramaCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sku['name'] as String,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${sku['skuCode']} · ${context.tr('Size {size}', {'size': sku['size']})} · ${sku['color']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CramaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatMoney(sku['priceCents'] as int, currency: sku['currency'] as String? ?? repo.currency)} · ${context.tr('{qty} in stock', {'qty': '${sku['stockQty'] ?? 0}'})}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed:
                        (sku['stockQty'] as int? ?? 0) <=
                            (_cart[sku['id']] ?? 0)
                        ? null
                        : () => _addSku(sku),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      (_cart[sku['id']] ?? 0) > 0
                          ? context.tr('In cart ({qty})', {
                              'qty': '${_cart[sku['id']]}',
                            })
                          : context.tr('Add'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    final cartPanel = _buildCartPanel(context, repo, activeSkus);

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 7, child: catalogPanel),
          const SizedBox(width: 24),
          Expanded(flex: 5, child: cartPanel),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [cartPanel, const SizedBox(height: 24), catalogPanel],
    );
  }

  Widget _buildCartPanel(
    BuildContext context,
    BusinessRepository repo,
    List<Map<String, dynamic>> activeSkus,
  ) {
    final skuById = {for (final s in activeSkus) s['id'] as String: s};
    var grossCents = 0;
    for (final entry in _cart.entries) {
      final sku = skuById[entry.key];
      if (sku != null) {
        grossCents += (sku['priceCents'] as int) * entry.value;
      }
    }
    final discountCents = _discount.text.trim().isEmpty
        ? 0
        : (parseMoney(_discount.text.trim()) ?? 0);
    final netTotal = (grossCents - discountCents).clamp(0, grossCents);
    final settings = repo.financeSettings;
    final taxBps = settings['taxMode'] == 'inclusive'
        ? (settings['taxBps'] as int? ?? 0)
        : 0;
    final tax = inclusiveTaxParts(netTotal, taxBps);

    return CramaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Current Basket'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_cart.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                context.tr('Add garments from the catalog or scan a SKU code.'),
              ),
            ),
          for (final entry in _cart.entries)
            if (skuById[entry.key] != null) ...[
              Builder(
                builder: (context) {
                  final sku = skuById[entry.key]!;
                  final stock = sku['stockQty'] as int? ?? 0;
                  final lineCents = (sku['priceCents'] as int) * entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${sku['name']} (${sku['size']})'),
                              Text(
                                '${sku['skuCode']} · ${formatMoney(lineCents, currency: repo.currency)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CramaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  if (entry.value <= 1) {
                                    _cart.remove(entry.key);
                                  } else {
                                    _cart[entry.key] = entry.value - 1;
                                  }
                                }),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${entry.value}'),
                        IconButton(
                          onPressed: _busy || entry.value >= stock
                              ? null
                              : () => _addSku(sku),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          const Divider(height: 24),
          DropdownButtonFormField<String?>(
            isExpanded: true,
            initialValue: _customerId,
            decoration: InputDecoration(labelText: context.tr('Customer')),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(context.tr('Walk-in customer')),
              ),
              for (final c in repo.customers)
                DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
            ],
            onChanged: _busy ? null : (v) => setState(() => _customerId = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _discount,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.tr('Discount ({currency})', {
                      'currency': repo.currency,
                    }),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _paymentMethod,
                  decoration: InputDecoration(labelText: context.tr('Payment')),
                  items: [
                    DropdownMenuItem(
                      value: 'cash',
                      child: Text(context.tr('Cash')),
                    ),
                    DropdownMenuItem(
                      value: 'card',
                      child: Text(context.tr('Card')),
                    ),
                    DropdownMenuItem(
                      value: 'upi',
                      child: Text(context.tr('UPI')),
                    ),
                    DropdownMenuItem(
                      value: 'split',
                      child: Text(context.tr('Split')),
                    ),
                    DropdownMenuItem(
                      value: 'other',
                      child: Text(context.tr('Other')),
                    ),
                  ],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _paymentMethod = v ?? 'cash'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLength: 500,
            decoration: InputDecoration(labelText: context.tr('Receipt note')),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Items subtotal: {amount}', {
              'amount': formatMoney(grossCents, currency: repo.currency),
            }),
          ),
          if (taxBps > 0)
            Text(
              context.tr('Included {label} ({rate}%): {amount}', {
                'label': settings['taxLabel'] ?? 'Tax',
                'rate': '${taxBps / 100}',
                'amount': formatMoney(tax.taxCents, currency: repo.currency),
              }),
            ),
          const SizedBox(height: 6),
          Text(
            context.tr('Total due: {amount}', {
              'amount': formatMoney(netTotal, currency: repo.currency),
            }),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                context.tr(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy || _cart.isEmpty ? null : () => _checkout(repo),
            icon: const Icon(Icons.point_of_sale_rounded),
            label: Text(
              _busy
                  ? context.tr('Recording sale…')
                  : context.tr('Complete sale'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesHistory(
    BuildContext context,
    BusinessRepository repo,
    List<Map<String, dynamic>> activeSkus,
  ) {
    final q = _salesSearch.text.trim().toLowerCase();
    final sales =
        repo
            .records('retail_sales')
            .where(
              (s) =>
                  '${s['receiptNumber']} ${s['customerName']} ${s['paymentMethod']} ${s['status']}'
                      .toLowerCase()
                      .contains(q),
            )
            .toList()
          ..sort(
            (a, b) =>
                (b['createdAt'] as String).compareTo(a['createdAt'] as String),
          );
    final returns = repo.records('retail_returns').toList()
      ..sort(
        (a, b) =>
            (b['createdAt'] as String).compareTo(a['createdAt'] as String),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _salesSearch,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: context.tr(
              'Search receipts by number, customer, or payment',
            ),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 16),
        if (sales.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(context.tr('No POS sales recorded yet.')),
          ),
        for (final sale in sales)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: CramaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sale['receiptNumber']} · ${sale['customerName']}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    '${sale['createdAt'].toString().split('T').first} · ${sale['paymentMethod'].toString().toUpperCase()} · ${context.tr('Status')}: ${context.tr('${sale['status']}')}',
                  ),
                  const SizedBox(height: 8),
                  for (final item in (sale['items'] as List? ?? []))
                    Text(
                      '• ${item['qty']} × ${item['name']} (${item['size']} / ${item['color']}) — ${formatMoney(item['lineTotalCents'] as int, currency: sale['currency'] as String)}',
                    ),
                  const SizedBox(height: 8),
                  Text(
                    '${context.tr('Total')}: ${formatMoney(sale['totalCents'] as int, currency: sale['currency'] as String)}'
                    '${(sale['returnedCents'] as int? ?? 0) > 0 ? ' · ${context.tr('Returned')}: ${formatMoney(sale['returnedCents'] as int, currency: sale['currency'] as String)}' : ''}',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            openFinancialDocument(context, 'receipt', sale),
                        icon: const Icon(Icons.receipt_long_outlined, size: 18),
                        label: Text(context.tr('Receipt PDF')),
                      ),
                      if (sale['status'] != 'returned')
                        FilledButton.tonalIcon(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) => _ReturnExchangeDialog(
                              repo: repo,
                              sale: sale,
                              activeSkus: activeSkus,
                            ),
                          ),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                          label: Text(context.tr('Return / Exchange')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (returns.isNotEmpty) ...[
          const SizedBox(height: 16),
          EditorialSectionTitle(context.tr('Recorded Returns & Exchanges')),
          for (final ret in returns)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CramaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${context.tr('${ret['kind']}').toUpperCase()} · ${ret['receiptNumber']}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('${context.tr('Reason')}: ${ret['reason']}'),
                    Text(
                      '${context.tr('Returned value: {amount}', {'amount': formatMoney(ret['returnedTotalCents'] as int, currency: ret['currency'] as String)})}'
                      '${ret['kind'] == 'exchange' ? ' · ${context.tr('Replacement: {amount}', {'amount': formatMoney(ret['replacementTotalCents'] as int, currency: ret['currency'] as String)})} · ${context.tr('Net delta: {amount}', {'amount': formatMoney(ret['netDeltaCents'] as int, currency: ret['currency'] as String)})}' : ''}',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ReturnExchangeDialog extends StatefulWidget {
  final BusinessRepository repo;
  final Map<String, dynamic> sale;
  final List<Map<String, dynamic>> activeSkus;
  const _ReturnExchangeDialog({
    required this.repo,
    required this.sale,
    required this.activeSkus,
  });
  @override
  State<_ReturnExchangeDialog> createState() => _ReturnExchangeDialogState();
}

class _ReturnExchangeDialogState extends State<_ReturnExchangeDialog> {
  final _requestId = newRequestId();
  final _reason = TextEditingController();
  final _returnQty = <String, int>{};
  final _restock = <String, bool>{};
  String _kind = 'return';
  String _paymentMethod = 'cash';
  String? _replacementSkuId;
  int _replacementQty = 1;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final items = (widget.sale['items'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final already = Map<String, int>.from(
      widget.sale['returnedQtyBySku'] as Map? ?? {},
    );
    for (final it in items) {
      final skuId = it['skuId'] as String;
      final remaining = (it['qty'] as int) - (already[skuId] ?? 0);
      if (remaining > 0) {
        _returnQty[skuId] = 0;
        _restock[skuId] = true;
      }
    }
    final firstAvailable = widget.activeSkus
        .where((s) => (s['stockQty'] as int? ?? 0) > 0)
        .firstOrNull;
    _replacementSkuId = firstAvailable?['id'] as String?;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final selected = _returnQty.entries.where((e) => e.value > 0).toList();
    if (selected.isEmpty) {
      setState(() => _error = 'Select at least one item quantity to return.');
      return;
    }
    if (_kind == 'exchange' && _replacementSkuId == null) {
      setState(() => _error = 'Choose a replacement SKU for the exchange.');
      return;
    }
    if (_reason.text.trim().isEmpty) {
      setState(() => _error = 'Enter a reason for the return or exchange.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repo.businessAction('POST', 'retail_returns', {
        'requestId': _requestId,
        'saleId': widget.sale['id'],
        'kind': _kind,
        'returnedItems': [
          for (final entry in selected)
            {
              'skuId': entry.key,
              'qty': entry.value,
              'restock': _restock[entry.key] ?? true,
            },
        ],
        'replacementItems': _kind == 'exchange'
            ? [
                {'skuId': _replacementSkuId, 'qty': _replacementQty},
              ]
            : const [],
        'paymentMethod': _paymentMethod,
        'reason': _reason.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'Could not record return/exchange.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = (widget.sale['items'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final already = Map<String, int>.from(
      widget.sale['returnedQtyBySku'] as Map? ?? {},
    );
    return AlertDialog(
      title: Text(
        '${context.tr('Return / Exchange')} · ${widget.sale['receiptNumber']}',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(context.tr('Return (Refund)')),
                    selected: _kind == 'return',
                    onSelected: (_) => setState(() => _kind = 'return'),
                  ),
                  ChoiceChip(
                    label: Text(context.tr('Exchange')),
                    selected: _kind == 'exchange',
                    onSelected: (_) => setState(() => _kind = 'exchange'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final it in items) ...[
                Builder(
                  builder: (context) {
                    final skuId = it['skuId'] as String;
                    final remaining =
                        (it['qty'] as int) - (already[skuId] ?? 0);
                    if (remaining <= 0) return const SizedBox.shrink();
                    final current = _returnQty[skuId] ?? 0;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${it['name']} (${it['size']}) · ${context.tr('max {qty}', {'qty': '$remaining'})}',
                              ),
                            ),
                            IconButton(
                              onPressed: current <= 0
                                  ? null
                                  : () => setState(
                                      () => _returnQty[skuId] = current - 1,
                                    ),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('$current'),
                            IconButton(
                              onPressed: current >= remaining
                                  ? null
                                  : () => setState(
                                      () => _returnQty[skuId] = current + 1,
                                    ),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(context.tr('Restock to inventory')),
                          value: _restock[skuId] ?? true,
                          onChanged: (v) =>
                              setState(() => _restock[skuId] = v ?? true),
                        ),
                      ],
                    );
                  },
                ),
              ],
              if (_kind == 'exchange') ...[
                const Divider(height: 24),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _replacementSkuId,
                  decoration: InputDecoration(
                    labelText: context.tr('Replacement SKU'),
                  ),
                  items: [
                    for (final sku in widget.activeSkus.where(
                      (s) => (s['stockQty'] as int? ?? 0) > 0,
                    ))
                      DropdownMenuItem(
                        value: sku['id'] as String,
                        child: Text(
                          '${sku['name']} (${sku['size']}) · ${sku['stockQty']} left · ${formatMoney(sku['priceCents'] as int, currency: sku['currency'] as String? ?? widget.repo.currency)}',
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _replacementSkuId = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text(context.tr('Replacement quantity'))),
                    IconButton(
                      onPressed: _replacementQty <= 1
                          ? null
                          : () => setState(() => _replacementQty--),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_replacementQty'),
                    IconButton(
                      onPressed: () => setState(() => _replacementQty++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _paymentMethod,
                decoration: InputDecoration(
                  labelText: context.tr('Settlement / refund method'),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'cash',
                    child: Text(context.tr('Cash')),
                  ),
                  DropdownMenuItem(
                    value: 'card',
                    child: Text(context.tr('Card')),
                  ),
                  DropdownMenuItem(
                    value: 'upi',
                    child: Text(context.tr('UPI')),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text(context.tr('Other')),
                  ),
                ],
                onChanged: (v) => setState(() => _paymentMethod = v ?? 'cash'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLength: 500,
                decoration: InputDecoration(labelText: context.tr('Reason')),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    context.tr(_error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(
            _busy
                ? context.tr('Saving…')
                : _kind == 'exchange'
                ? context.tr('Confirm exchange')
                : context.tr('Confirm return'),
          ),
        ),
      ],
    );
  }
}
