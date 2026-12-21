import 'package:flutter/material.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/operations_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/operation_form.dart';

class InventoryScreen extends StatefulWidget {
  final String initialQuery;
  final bool initialSuppliers;
  final String? initialTab;
  const InventoryScreen({
    super.key,
    this.initialQuery = '',
    this.initialSuppliers = false,
    this.initialTab,
  });
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final TextEditingController _search;
  late String _tab;
  bool _archived = false, _lowOnly = false;
  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
    _tab =
        widget.initialTab ??
        (widget.initialSuppliers ? 'suppliers' : 'materials');
  }

  @override
  void didUpdateWidget(InventoryScreen old) {
    super.didUpdateWidget(old);
    if (old.initialQuery != widget.initialQuery) {
      _search.text = widget.initialQuery;
    }
    if (old.initialTab != widget.initialTab ||
        old.initialSuppliers != widget.initialSuppliers) {
      _tab =
          widget.initialTab ??
          (widget.initialSuppliers ? 'suppliers' : 'materials');
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), query = _search.text.toLowerCase();
    final suppliers =
        repo.suppliers
            .where(
              (s) =>
                  s.archived == _archived &&
                  '${s.name} ${s.phone} ${s.email}'.toLowerCase().contains(
                    query,
                  ),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    final materials =
        repo.materials
            .where(
              (m) =>
                  m.archived == _archived &&
                  (!_lowOnly || m.lowStock) &&
                  '${m.name} ${m.sku} ${repo.suppliers.where((s) => s.id == m.supplierId).firstOrNull?.name ?? ''}'
                      .toLowerCase()
                      .contains(query),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    final skus =
        repo.records('retail_skus').where((s) {
          final archived = s['archived'] == true;
          final qty = s['stockQty'] as int? ?? 0;
          final minQty = s['minStockQty'] as int? ?? 0;
          final haystack =
              '${s['name']} ${s['skuCode']} ${s['category']} ${s['size']} ${s['color']} ${s['brand'] ?? ''}'
                  .toLowerCase();
          return archived == _archived &&
              (!_lowOnly || qty <= minQty) &&
              haystack.contains(query);
        }).toList()..sort(
          (a, b) => (a['name'] as String).compareTo(b['name'] as String),
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(
            eyebrow: context.tr('The material & retail library'),
            title: context.tr('The fabric of your studio.'),
            subtitle: context.tr(
              'Track bespoke materials, suppliers, and ready-to-wear retail SKUs.',
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ChoiceChip(
                label: Text(context.tr('Materials')),
                selected: _tab == 'materials',
                onSelected: (_) => setState(() => _tab = 'materials'),
              ),
              ChoiceChip(
                label: Text(context.tr('Ready-to-Wear SKUs')),
                selected: _tab == 'skus',
                onSelected: (_) => setState(() => _tab = 'skus'),
              ),
              ChoiceChip(
                label: Text(context.tr('Suppliers')),
                selected: _tab == 'suppliers',
                onSelected: (_) => setState(() => _tab = 'suppliers'),
              ),
              FilterChip(
                label: Text(context.tr('Archived')),
                selected: _archived,
                onSelected: (v) => setState(() => _archived = v),
              ),
              if (_tab != 'suppliers')
                FilterChip(
                  label: Text(context.tr('Low stock')),
                  selected: _lowOnly,
                  onSelected: (v) => setState(() => _lowOnly = v),
                ),
              if (repo.canManageStock)
                FilledButton.icon(
                  onPressed: () => _tab == 'suppliers'
                      ? _supplierForm(context, repo)
                      : _tab == 'skus'
                      ? _skuForm(context, repo)
                      : _materialForm(context, repo),
                  icon: const Icon(Icons.add),
                  label: Text(
                    _tab == 'suppliers'
                        ? context.tr('New supplier')
                        : _tab == 'skus'
                        ? context.tr('New SKU')
                        : context.tr('New material'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: _tab == 'skus'
                  ? context.tr('Search SKUs by name, barcode, size, or color')
                  : context.tr('Search materials or suppliers'),
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 20),
          if ((_tab == 'suppliers'
              ? suppliers.isEmpty
              : _tab == 'skus'
              ? skus.isEmpty
              : materials.isEmpty))
            Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                _tab == 'skus'
                    ? context.tr(
                        'No matching ready-to-wear SKUs. Add a SKU to start selling on POS.',
                      )
                    : context.tr(
                        'No matching records. Add a material or supplier to begin.',
                      ),
              ),
            ),
          if (_tab == 'skus')
            for (final sku in skus)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sku['name'] as String,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        [
                          sku['skuCode'],
                          context.tr('${sku['category']}'),
                          context.tr('Size {size}', {'size': sku['size']}),
                          sku['color'],
                          if ((sku['brand'] ?? '').toString().isNotEmpty)
                            sku['brand'],
                        ].join(' · '),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 20,
                        runSpacing: 8,
                        children: [
                          Text(
                            context.tr('In stock: {qty} pcs', {
                              'qty': '${sku['stockQty'] ?? 0}',
                            }),
                          ),
                          Text(
                            context.tr('Retail: {amount}', {
                              'amount': formatMoney(
                                sku['priceCents'] as int,
                                currency:
                                    sku['currency'] as String? ?? repo.currency,
                              ),
                            }),
                          ),
                          Text(
                            context.tr('Cost: {amount}', {
                              'amount': formatMoney(
                                sku['costCents'] as int? ?? 0,
                                currency:
                                    sku['currency'] as String? ?? repo.currency,
                              ),
                            }),
                          ),
                          Text(
                            context.tr('Reorder at: {qty} pcs', {
                              'qty': '${sku['minStockQty'] ?? 0}',
                            }),
                          ),
                        ],
                      ),
                      if ((sku['stockQty'] as int? ?? 0) <=
                              (sku['minStockQty'] as int? ?? 0) &&
                          sku['archived'] != true)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            context.tr('Low stock · consider replenishing'),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (repo.canManageStock && sku['archived'] != true)
                            TextButton(
                              onPressed: () =>
                                  _skuAdjustForm(context, repo, sku),
                              child: Text(context.tr('Adjust stock')),
                            ),
                          if (repo.canManageStock)
                            TextButton(
                              onPressed: () => _skuForm(context, repo, sku),
                              child: Text(context.tr('Edit SKU')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          if (_tab == 'suppliers')
            for (final supplier in suppliers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (supplier.phone.isNotEmpty) Text(supplier.phone),
                      if (supplier.email.isNotEmpty) Text(supplier.email),
                      if (supplier.notes.isNotEmpty) Text(supplier.notes),
                      if (repo.canManageStock)
                        TextButton(
                          onPressed: () =>
                              _supplierForm(context, repo, supplier),
                          child: Text(context.tr('Edit supplier')),
                        ),
                    ],
                  ),
                ),
              ),
          if (_tab == 'materials')
            for (final material in materials)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        material.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        [
                          material.sku,
                          repo.suppliers
                                  .where((s) => s.id == material.supplierId)
                                  .firstOrNull
                                  ?.name ??
                              '',
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 20,
                        runSpacing: 8,
                        children: [
                          Text(
                            context.tr('On hand: {qty} {unit}', {
                              'qty': formatQuantity(material.quantityMilli),
                              'unit': material.unit,
                            }),
                          ),
                          Text(
                            context.tr('Reserved: {qty} {unit}', {
                              'qty': formatQuantity(material.reservedMilli),
                              'unit': material.unit,
                            }),
                          ),
                          Text(
                            context.tr('Available: {qty} {unit}', {
                              'qty': formatQuantity(material.availableMilli),
                              'unit': material.unit,
                            }),
                          ),
                        ],
                      ),
                      Text(
                        context
                            .tr('Unit cost: {cost} · Reorder at {min} {unit}', {
                              'cost': formatMoney(
                                material.costCents,
                                currency: material.currency,
                              ),
                              'min': formatQuantity(material.minimumMilli),
                              'unit': material.unit,
                            }),
                      ),
                      if (material.lowStock && !material.archived)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            context.tr('Low stock · consider replenishing'),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (repo.canManageStock && !material.archived)
                            TextButton(
                              onPressed: () =>
                                  _stockForm(context, repo, material),
                              child: Text(context.tr('Record movement')),
                            ),
                          TextButton(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _StockHistory(
                                repository: repo,
                                material: material,
                              ),
                            ),
                            child: Text(context.tr('Stock history')),
                          ),
                          if (material.reservedMilli > 0)
                            TextButton(
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => _Reservations(
                                  repository: repo,
                                  material: material,
                                ),
                              ),
                              child: Text(context.tr('View reservations')),
                            ),
                          if (repo.canManageStock)
                            TextButton(
                              onPressed: () =>
                                  _materialForm(context, repo, material),
                              child: Text(context.tr('Edit material')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

String? _email(String v) =>
    v.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
    ? 'Enter a valid email.'
    : null;
String? _quantity(String v) => parseQuantity(v) == null
    ? 'Use a non-negative number with up to three decimals.'
    : null;
Future<void> _supplierForm(
  BuildContext context,
  BusinessRepository repo, [
  Supplier? old,
]) async {
  final id = old?.id ?? newRequestId();
  await showOperationForm(
    context,
    title: old == null ? 'New supplier' : 'Edit supplier',
    fields: [
      OperationField(
        'name',
        'Supplier name',
        value: old?.name ?? '',
        required: true,
      ),
      OperationField('phone', 'Phone', value: old?.phone ?? '', maxLength: 40),
      OperationField(
        'email',
        'Email',
        value: old?.email ?? '',
        validate: _email,
        maxLength: 254,
      ),
      OperationField(
        'notes',
        'Notes',
        value: old?.notes ?? '',
        multiline: true,
        maxLength: 2000,
      ),
      if (old != null)
        OperationField(
          'archived',
          'Status',
          value: '${old.archived}',
          choices: const {'false': 'Active', 'true': 'Archived'},
        ),
    ],
    save: (v) => repo.saveSupplier(
      Supplier(
        id: id,
        name: v['name']!,
        phone: v['phone']!,
        email: v['email']!,
        notes: v['notes']!,
        archived: v['archived'] == 'true',
      ),
    ),
  );
}

Future<void> _materialForm(
  BuildContext context,
  BusinessRepository repo, [
  StudioMaterial? old,
]) async {
  final id = old?.id ?? newRequestId();
  await showOperationForm(
    context,
    title: old == null ? 'New material' : 'Edit material',
    help:
        'Quantities change through stock movements. The unit stays fixed so historical quantities keep their meaning.',
    fields: [
      OperationField(
        'name',
        'Material name',
        value: old?.name ?? '',
        required: true,
      ),
      OperationField(
        'sku',
        'Reference / SKU',
        value: old?.sku ?? '',
        maxLength: 80,
      ),
      OperationField(
        'unit',
        'Unit',
        value: old?.unit ?? 'm',
        enabled: old == null,
        choices: const {
          'm': 'Metres',
          'yd': 'Yards',
          'pcs': 'Pieces',
          'kg': 'Kilograms',
        },
      ),
      OperationField(
        'supplier',
        'Supplier',
        value: old?.supplierId ?? '',
        choices: {
          '': 'No supplier',
          for (final s in repo.suppliers.where(
            (s) => !s.archived || s.id == old?.supplierId,
          ))
            s.id: s.name,
        },
      ),
      OperationField(
        'minimum',
        'Low stock threshold',
        value: formatQuantity(old?.minimumMilli ?? 0),
        validate: _quantity,
      ),
      OperationField(
        'cost',
        context.tr('Unit cost ({currency})', {
          'currency': old?.currency ?? repo.currency,
        }),
        value: ((old?.costCents ?? 0) / 100).toStringAsFixed(2),
        validate: (v) => parseMoney(v) == null
            ? 'Enter a valid amount with up to two decimals.'
            : null,
      ),
      if (old != null)
        OperationField(
          'archived',
          'Status',
          value: '${old.archived}',
          choices: const {'false': 'Active', 'true': 'Archived'},
        ),
    ],
    save: (v) => repo.saveMaterial(
      StudioMaterial(
        currency: old?.currency ?? repo.currency,
        id: id,
        name: v['name']!,
        sku: v['sku']!,
        unit: v['unit']!,
        supplierId: v['supplier']!.isEmpty ? null : v['supplier'],
        minimumMilli: parseQuantity(v['minimum']!)!,
        costCents: parseMoney(v['cost']!)!,
        archived: v['archived'] == 'true',
      ),
    ),
  );
}

Future<void> _stockForm(
  BuildContext context,
  BusinessRepository repo,
  StudioMaterial material,
) async {
  final requestId = newRequestId();
  await showOperationForm(
    context,
    title: context.tr('Stock · {name}', {'name': material.name}),
    button: 'Record movement',
    help: context.tr(
      'Available: {qty} {unit}. Reserve for an order before using reserved stock. Release unused reservations when closing an order. Check stock history before repeating a movement after a connection error.',
      {'qty': formatQuantity(material.availableMilli), 'unit': material.unit},
    ),
    fields: [
      const OperationField(
        'kind',
        'Movement',
        value: 'receive',
        choices: {
          'receive': 'Receive stock',
          'use': 'Use available stock / write off',
          'reserve': 'Reserve for order',
          'release': 'Release order reservation',
          'useReserved': 'Use order reservation',
        },
      ),
      OperationField(
        'quantity',
        context.tr('Quantity ({unit})', {'unit': material.unit}),
        required: true,
        validate: (v) => parseQuantity(v) == null || parseQuantity(v) == 0
            ? 'Enter a quantity greater than zero, up to three decimals.'
            : null,
      ),
      OperationField(
        'order',
        'Order (reservations only)',
        value: '',
        choices: {
          '': 'No order',
          for (final o in repo.orders)
            o.id:
                '${o.id} · ${repo.customer(o.customerId)?.name ?? ''} · ${o.stage.label}',
        },
      ),
      const OperationField(
        'note',
        'Movement note',
        multiline: true,
        maxLength: 1000,
      ),
    ],
    save: (v) => repo.moveStock(
      material.id,
      requestId: requestId,
      kind: v['kind']!,
      quantityMilli: parseQuantity(v['quantity']!)!,
      orderId: v['order']!.isEmpty ? null : v['order'],
      note: v['note']!,
    ),
  );
}

class _StockHistory extends StatefulWidget {
  final BusinessRepository repository;
  final StudioMaterial material;
  const _StockHistory({required this.repository, required this.material});
  @override
  State<_StockHistory> createState() => _StockHistoryState();
}

class _StockHistoryState extends State<_StockHistory> {
  final _rows = <StockMovement>[];
  String? _cursor, _error;
  bool _busy = false, _loaded = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final page = await widget.repository.loadMovements(
        widget.material.id,
        cursor: _cursor,
      );
      if (mounted) {
        setState(() {
          _rows.addAll(page.rows);
          _cursor = page.nextCursor;
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load stock history. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      context.tr('{name} · Stock history', {'name': widget.material.name}),
    ),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final m in _rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${context.tr(m.kind)} · ${formatQuantity(m.quantityMilli)} ${widget.material.unit}',
                    ),
                    Text(
                      '${m.createdAt.replaceFirst('T', ' ').split('.').first} ${m.orderId ?? ''}',
                    ),
                    if (m.note.isNotEmpty) Text(m.note),
                  ],
                ),
              ),
            if (_loaded && _rows.isEmpty)
              Text(context.tr('No stock movements recorded.')),
            if (_error != null) Text(context.tr(_error!)),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (!_busy && (_error != null || _cursor != null))
              TextButton(
                onPressed: _load,
                child: Text(
                  _error != null
                      ? context.tr('Try again')
                      : context.tr('Load older movements'),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Close')),
      ),
    ],
  );
}

class _Reservations extends StatefulWidget {
  final BusinessRepository repository;
  final StudioMaterial material;
  const _Reservations({required this.repository, required this.material});
  @override
  State<_Reservations> createState() => _ReservationsState();
}

class _ReservationsState extends State<_Reservations> {
  final _rows = <({String orderId, int quantityMilli})>[];
  String? _cursor, _error;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final page = await widget.repository.loadReservations(
        widget.material.id,
        cursor: _cursor,
      );
      if (mounted) {
        setState(() {
          _rows.addAll(page.rows);
          _cursor = page.nextCursor;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load reservations.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      context.tr('{name} · Reservations', {'name': widget.material.name}),
    ),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in _rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  '${row.orderId} · ${formatQuantity(row.quantityMilli)} ${widget.material.unit}\n${context.tr(widget.repository.order(row.orderId)?.stage.label ?? '')}',
                ),
              ),
            if (!_busy && _rows.isEmpty && _error == null)
              Text(context.tr('No order reservations.')),
            if (_error != null) Text(context.tr(_error!)),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (!_busy && (_cursor != null || _error != null))
              TextButton(
                onPressed: _load,
                child: Text(
                  _error == null
                      ? context.tr('Load more')
                      : context.tr('Try again'),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Close')),
      ),
    ],
  );
}

Future<void> _skuForm(
  BuildContext context,
  BusinessRepository repo, [
  Map<String, dynamic>? sku,
]) {
  final id = sku?['id'] as String? ?? newRequestId();
  final costCents = sku?['costCents'] as int? ?? 0;
  final priceCents = sku?['priceCents'] as int? ?? 0;
  return showOperationForm(
    context,
    title: sku == null ? 'New ready-to-wear SKU' : 'Edit ready-to-wear SKU',
    help:
        'Each active SKU code / barcode must be unique. Clear remaining stock to zero before archiving.',
    fields: [
      OperationField(
        'skuCode',
        'SKU code / barcode',
        value: sku?['skuCode'] as String? ?? '',
        required: true,
        validate: (v) => v.trim().isEmpty ? 'Enter a SKU code.' : null,
      ),
      OperationField(
        'name',
        'Product name',
        value: sku?['name'] as String? ?? '',
        required: true,
        validate: (v) => v.trim().isEmpty ? 'Enter a product name.' : null,
      ),
      OperationField(
        'category',
        'Category',
        value: sku?['category'] as String? ?? 'Ready-to-Wear',
        choices: {
          'Ready-to-Wear': 'Ready-to-Wear',
          'Kurtas': 'Kurtas',
          'Dresses': 'Dresses',
          'Shirts': 'Shirts',
          'Trousers': 'Trousers',
          'Sarees': 'Sarees',
          'Accessories': 'Accessories',
          if (sku?['category'] != null &&
              ![
                'Ready-to-Wear',
                'Kurtas',
                'Dresses',
                'Shirts',
                'Trousers',
                'Sarees',
                'Accessories',
              ].contains(sku!['category']))
            sku['category'] as String: sku['category'] as String,
        },
      ),
      OperationField(
        'size',
        'Size',
        value: sku?['size'] as String? ?? 'M',
        choices: {
          'XS': 'XS',
          'S': 'S',
          'M': 'M',
          'L': 'L',
          'XL': 'XL',
          'XXL': 'XXL',
          'Free Size': 'Free Size',
          if (sku?['size'] != null &&
              ![
                'XS',
                'S',
                'M',
                'L',
                'XL',
                'XXL',
                'Free Size',
              ].contains(sku!['size']))
            sku['size'] as String: sku['size'] as String,
        },
      ),
      OperationField(
        'color',
        'Color',
        value: sku?['color'] as String? ?? '',
        required: true,
        validate: (v) => v.trim().isEmpty ? 'Enter a color.' : null,
      ),
      OperationField(
        'brand',
        'Brand / collection',
        value: sku?['brand'] as String? ?? '',
      ),
      OperationField(
        'cost',
        'Unit cost',
        value: sku == null ? '0.00' : (costCents / 100).toStringAsFixed(2),
        validate: (v) =>
            parseMoney(v) == null ? 'Enter a valid cost amount.' : null,
      ),
      OperationField(
        'price',
        'Selling price',
        value: sku == null ? '' : (priceCents / 100).toStringAsFixed(2),
        required: true,
        validate: (v) {
          final parsed = parseMoney(v);
          return parsed == null || parsed <= 0
              ? 'Selling price must be greater than zero.'
              : null;
        },
      ),
      OperationField(
        'minStockQty',
        'Low-stock reorder threshold (pcs)',
        value: '${sku?['minStockQty'] ?? 2}',
        validate: (v) {
          final parsed = int.tryParse(v.trim());
          return parsed == null || parsed < 0
              ? 'Enter zero or a positive whole number.'
              : null;
        },
      ),
      if (sku == null)
        OperationField(
          'stockQty',
          'Opening stock (pcs)',
          value: '0',
          validate: (v) {
            final parsed = int.tryParse(v.trim());
            return parsed == null || parsed < 0
                ? 'Enter zero or a positive whole number.'
                : null;
          },
        ),
      if (sku != null)
        OperationField(
          'archived',
          'Archive SKU',
          value: sku['archived'] == true ? 'true' : 'false',
          choices: const {'false': 'Active SKU', 'true': 'Archived'},
        ),
    ],
    save: (v) => repo.businessAction('PUT', 'retail_skus/$id', {
      'skuCode': v['skuCode']!.trim().toUpperCase(),
      'name': v['name']!.trim(),
      'category': v['category']!.trim(),
      'size': v['size']!.trim(),
      'color': v['color']!.trim(),
      'brand': v['brand']!.trim(),
      'costCents': parseMoney(v['cost']!) ?? 0,
      'priceCents': parseMoney(v['price']!)!,
      'minStockQty': int.tryParse(v['minStockQty']!.trim()) ?? 0,
      if (sku == null)
        'stockQty': int.tryParse(v['stockQty']!.trim()) ?? 0
      else
        'archived': v['archived'] == 'true',
    }),
  );
}

Future<void> _skuAdjustForm(
  BuildContext context,
  BusinessRepository repo,
  Map<String, dynamic> sku,
) {
  final requestId = newRequestId();
  return showOperationForm(
    context,
    title: context.tr('Adjust stock · {name}', {'name': sku['name']}),
    button: 'Apply adjustment',
    help: context.tr(
      'Current on-hand stock: {qty} pcs ({code} · {size} · {color}). Use positive numbers to add stock or negative numbers to deduct.',
      {
        'qty': '${sku['stockQty'] ?? 0}',
        'code': sku['skuCode'],
        'size': sku['size'],
        'color': sku['color'],
      },
    ),
    fields: [
      OperationField(
        'delta',
        'Quantity change (+/- pcs)',
        required: true,
        validate: (v) {
          final parsed = int.tryParse(v.trim());
          return parsed == null || parsed == 0
              ? 'Enter a non-zero whole number.'
              : null;
        },
      ),
      OperationField(
        'reason',
        'Reason',
        required: true,
        validate: (v) => v.trim().isEmpty ? 'Enter a reason.' : null,
      ),
    ],
    save: (v) =>
        repo.businessAction('POST', 'retail_skus/${sku['id']}/adjust', {
          'requestId': requestId,
          'delta': int.parse(v['delta']!.trim()),
          'reason': v['reason']!.trim(),
        }),
  );
}
