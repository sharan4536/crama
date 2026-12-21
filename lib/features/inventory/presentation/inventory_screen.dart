import 'package:flutter/material.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/operations_models.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/operation_form.dart';

class InventoryScreen extends StatefulWidget {
  final String initialQuery;
  final bool initialSuppliers;
  const InventoryScreen({
    super.key,
    this.initialQuery = '',
    this.initialSuppliers = false,
  });
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final TextEditingController _search;
  bool _suppliers = false, _archived = false, _lowOnly = false;
  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
    _suppliers = widget.initialSuppliers;
  }

  @override
  void didUpdateWidget(InventoryScreen old) {
    super.didUpdateWidget(old);
    if (old.initialQuery != widget.initialQuery) {
      _search.text = widget.initialQuery;
    }
    if (old.initialSuppliers != widget.initialSuppliers) {
      _suppliers = widget.initialSuppliers;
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EditorialHeader(
            eyebrow: 'The material library',
            title: 'The fabric of your studio.',
            subtitle: 'Track materials, suppliers and every stock movement.',
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ChoiceChip(
                label: const Text('Materials'),
                selected: !_suppliers,
                onSelected: (_) => setState(() => _suppliers = false),
              ),
              ChoiceChip(
                label: const Text('Suppliers'),
                selected: _suppliers,
                onSelected: (_) => setState(() => _suppliers = true),
              ),
              FilterChip(
                label: const Text('Archived'),
                selected: _archived,
                onSelected: (v) => setState(() => _archived = v),
              ),
              if (!_suppliers)
                FilterChip(
                  label: const Text('Low stock'),
                  selected: _lowOnly,
                  onSelected: (v) => setState(() => _lowOnly = v),
                ),
              if (repo.canManageStock)
                FilledButton.icon(
                  onPressed: () => _suppliers
                      ? _supplierForm(context, repo)
                      : _materialForm(context, repo),
                  icon: const Icon(Icons.add),
                  label: Text(_suppliers ? 'New supplier' : 'New material'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Search materials or suppliers',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 20),
          if ((_suppliers ? suppliers.isEmpty : materials.isEmpty))
            const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'No matching records. Add a material or supplier to begin.',
              ),
            ),
          if (_suppliers)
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
                          child: const Text('Edit supplier'),
                        ),
                    ],
                  ),
                ),
              ),
          if (!_suppliers)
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
                            'On hand: ${formatQuantity(material.quantityMilli)} ${material.unit}',
                          ),
                          Text(
                            'Reserved: ${formatQuantity(material.reservedMilli)} ${material.unit}',
                          ),
                          Text(
                            'Available: ${formatQuantity(material.availableMilli)} ${material.unit}',
                          ),
                        ],
                      ),
                      Text(
                        'Unit cost: ${formatMoney(material.costCents, currency: material.currency)} · Reorder at ${formatQuantity(material.minimumMilli)} ${material.unit}',
                      ),
                      if (material.lowStock && !material.archived)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Low stock · consider replenishing'),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (repo.canManageStock && !material.archived)
                            TextButton(
                              onPressed: () =>
                                  _stockForm(context, repo, material),
                              child: const Text('Record movement'),
                            ),
                          TextButton(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _StockHistory(
                                repository: repo,
                                material: material,
                              ),
                            ),
                            child: const Text('Stock history'),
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
                              child: const Text('View reservations'),
                            ),
                          if (repo.canManageStock)
                            TextButton(
                              onPressed: () =>
                                  _materialForm(context, repo, material),
                              child: const Text('Edit material'),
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
        'Unit cost (${old?.currency ?? repo.currency})',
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
    title: 'Stock · ${material.name}',
    button: 'Record movement',
    help:
        'Available: ${formatQuantity(material.availableMilli)} ${material.unit}. Reserve for an order before using reserved stock. Release unused reservations when closing an order. Check stock history before repeating a movement after a connection error.',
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
        'Quantity (${material.unit})',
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
    title: Text('${widget.material.name} · Stock history'),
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
                      '${m.kind} · ${formatQuantity(m.quantityMilli)} ${widget.material.unit}',
                    ),
                    Text(
                      '${m.createdAt.replaceFirst('T', ' ').split('.').first} ${m.orderId ?? ''}',
                    ),
                    if (m.note.isNotEmpty) Text(m.note),
                  ],
                ),
              ),
            if (_loaded && _rows.isEmpty)
              const Text('No stock movements recorded.'),
            if (_error != null) Text(_error!),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (!_busy && (_error != null || _cursor != null))
              TextButton(
                onPressed: _load,
                child: Text(
                  _error != null ? 'Try again' : 'Load older movements',
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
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
    title: Text('${widget.material.name} · Reservations'),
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
                  '${row.orderId} · ${formatQuantity(row.quantityMilli)} ${widget.material.unit}\n${widget.repository.order(row.orderId)?.stage.label ?? ''}',
                ),
              ),
            if (!_busy && _rows.isEmpty && _error == null)
              const Text('No order reservations.'),
            if (_error != null) Text(_error!),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (!_busy && (_cursor != null || _error != null))
              TextButton(
                onPressed: _load,
                child: Text(_error == null ? 'Load more' : 'Try again'),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}
