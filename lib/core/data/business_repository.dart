import 'package:flutter/widgets.dart';
import 'business_models.dart';
import 'operations_models.dart';
import 'finance_models.dart';
import 'finance_local.dart';

/// The UI uses this contract; an API adapter can own authentication and syncing.
abstract class BusinessRepository extends ChangeNotifier {
  final localFinance = LocalFinanceStore();
  List<Garment> get garments {
    final catalog = {
      for (final g in garmentCatalog) g.id: g,
      for (final j in records('garments'))
        j['id'] as String: Garment.fromJson(j),
    };
    return catalog.values.map((g) {
      if (g.recipe != 'set') return g;
      final children = g.components
          .map((id) => catalog[id])
          .whereType<Garment>()
          .toList();
      return Garment.fromJson({
        ...g.toJson(),
        'archived':
            g.archived ||
            children.length != g.components.length ||
            children.any((c) => c.archived),
        'measurements': [
          for (final c in children)
            for (final k in c.requiredMeasurements) '${c.id}_$k',
        ],
        'labels': {
          for (final c in children)
            for (final k in c.requiredMeasurements)
              '${c.id}_$k': '${c.name} · ${c.label(k)}',
        },
      });
    }).toList();
  }

  List<Map<String, dynamic>> records(String collection) =>
      localFinance.records(collection);
  Map<String, dynamic> get financeSettings =>
      localFinance.settings ?? defaultFinanceSettings(currency);
  Future<Map<String, dynamic>> businessAction(
    String method,
    String path, [
    Map<String, dynamic> body = const {},
  ]) async {
    final result = await localFinance.action(this, method, path, body);
    notifyListeners();
    return result;
  }

  void applyOrderAdjustment(String id, int credited, int refunded) =>
      throw const BusinessException('Order adjustments are unavailable.');
  Future<ReservationPage> loadReservations(String id, {String? cursor}) =>
      throw const BusinessException('Reservations are unavailable.');
  List<StudioMaterial> get materials => const [];
  List<Supplier> get suppliers => const [];
  BusinessProfile get businessProfile => BusinessProfile(legalName: studioName);
  String get memberRole => 'owner';
  String get currency => localFinance.settings?['currency'] as String? ?? 'USD';
  bool get canManageStock => ['owner', 'manager'].contains(memberRole);
  Future<void> saveProfile(BusinessProfile value) =>
      throw const BusinessException('Business settings are unavailable.');
  Future<void> saveSupplier(Supplier value) =>
      throw const BusinessException('Suppliers are unavailable.');
  Future<void> saveMaterial(StudioMaterial value) =>
      throw const BusinessException('Materials are unavailable.');
  Future<void> moveStock(
    String id, {
    required String requestId,
    required String kind,
    required int quantityMilli,
    String? orderId,
    String note = '',
  }) => throw const BusinessException('Stock movements are unavailable.');
  Future<MovementPage> loadMovements(String id, {String? cursor}) =>
      throw const BusinessException('Stock history is unavailable.');
  bool get isDemo;
  String get studioName => 'Demo studio';
  String? get syncStatus => null;
  VoidCallback? get onSignOut => null;
  VoidCallback? get onSwitchWorkspace => null;
  bool get subscriptionRequired => false;
  bool get canWriteBusiness => true;
  List<Customer> get customers;
  List<StudioOrder> get orders;
  List<OrderDraft> get drafts;
  Customer? customer(String id);
  StudioOrder? order(String id);
  OrderDraft? draft(String id);
  Future<Customer> createCustomer({
    required String name,
    required String phone,
    required String email,
    String? operationId,
  });
  Future<void> saveDraft(OrderDraft draft);
  Future<void> deleteDraft(String id);
  Future<StudioOrder> createOrder(OrderDraft draft);
  Future<void> changeOrderStage(String id, OrderStage stage);
  Future<void> recordPayment(
    String orderId,
    int amountCents, {
    String? operationId,
  });
}

class BusinessException implements Exception {
  final String message;
  const BusinessException(this.message);
  @override
  String toString() => message;
}

/// Explicit preview data. Never used as a substitute for connected storage.
class DemoBusinessRepository extends BusinessRepository
    with LocalStudioOperations {
  @override
  void applyOrderAdjustment(String id, int credited, int refunded) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index < 0) throw const BusinessException('Order not found.');
    _orders[index] = StudioOrder.fromJson({
      ..._orders[index].toJson(),
      'creditedCents': credited,
      'refundedCents': refunded,
    });
  }

  final List<Customer> _customers;
  final List<StudioOrder> _orders;
  final List<OrderDraft> _drafts = [];
  final Map<String, String> _submittedDrafts = {};
  final Map<String, String> _customerRequests = {};
  final Map<String, (String, int)> _paymentRequests = {};
  int _nextOrder = 8925;
  int _nextCustomer = 6;
  DemoBusinessRepository({bool seed = true})
    : _customers = seed
          ? [
              Customer(
                id: 'customer-1',
                name: 'Eleanor Vance',
                phone: '+1 (555) 019-2834',
                measurements: {
                  'chest': 34,
                  'waist': 26,
                  'hips': 36,
                  'shoulder': 16,
                  'length': 54,
                },
              ),
              Customer(
                id: 'customer-2',
                name: 'Julian Thorne',
                phone: '+44 7700 900077',
              ),
              Customer(id: 'customer-3', name: 'Elena Rostova'),
              Customer(id: 'customer-4', name: 'Marcus Thorne'),
              Customer(id: 'customer-5', name: 'Sarah Jenkins'),
            ]
          : [],
      _orders = seed
          ? [
              StudioOrder(
                id: 'ORD-8924',
                customerId: 'customer-3',
                garmentId: 'gown-a-line',
                itemName: 'Bespoke Gown',
                createdAt: DateTime.now(),
                dueDate: DateTime.now().add(const Duration(days: 7)),
                priceCents: 420000,
                paidCents: 210000,
              ),
              StudioOrder(
                id: 'ORD-8921',
                customerId: 'customer-4',
                garmentId: 'tailored-suit',
                itemName: 'Tailored Suit',
                createdAt: DateTime.now(),
                dueDate: DateTime.now().add(const Duration(days: 2)),
                priceCents: 385000,
                paidCents: 385000,
                stage: OrderStage.ready,
              ),
              StudioOrder(
                id: 'ORD-8910',
                customerId: 'customer-5',
                garmentId: 'leather-holdall',
                itemName: 'Leather Holdall',
                createdAt: DateTime.now(),
                dueDate: DateTime.now(),
                priceCents: 120000,
                paidCents: 120000,
                stage: OrderStage.delivered,
              ),
            ]
          : [] {
    if (seed) {
      localFinance.seedRetailSkus(currency);
    }
  }
  @override
  bool get isDemo => true;
  @override
  List<Customer> get customers => List.unmodifiable(_customers);
  @override
  List<StudioOrder> get orders => List.unmodifiable(_orders);
  @override
  List<OrderDraft> get drafts => List.unmodifiable(_drafts);
  @override
  Customer? customer(String id) =>
      _customers.where((item) => item.id == id).firstOrNull;
  @override
  StudioOrder? order(String id) =>
      _orders.where((item) => item.id == id).firstOrNull;
  @override
  OrderDraft? draft(String id) =>
      _drafts.where((item) => item.id == id).firstOrNull;
  @override
  Future<Customer> createCustomer({
    required String name,
    required String phone,
    required String email,
    String? operationId,
  }) async {
    if (operationId != null && _customerRequests.containsKey(operationId)) {
      return customer(_customerRequests[operationId]!)!;
    }
    if (name.trim().length < 2) {
      throw const BusinessException(
        'Enter a customer name with at least two characters.',
      );
    }
    if (email.trim().isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim())) {
      throw const BusinessException('Enter a valid email address.');
    }
    final result = Customer(
      id: 'customer-${_nextCustomer++}',
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
    _customers.add(result);
    if (operationId != null) _customerRequests[operationId] = result.id;
    notifyListeners();
    return result;
  }

  @override
  Future<void> saveDraft(OrderDraft draft) async {
    if (_submittedDrafts.containsKey(draft.id)) {
      throw const BusinessException('This draft has already been submitted.');
    }
    _drafts.removeWhere((item) => item.id == draft.id);
    _drafts.insert(0, draft);
    notifyListeners();
  }

  @override
  Future<void> deleteDraft(String id) async {
    _drafts.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  @override
  Future<StudioOrder> createOrder(OrderDraft draft) async {
    final existing = _submittedDrafts[draft.id];
    if (existing != null) return order(existing)!;
    validateOrderDraft(draft, this);
    final garment = garments.firstWhere((item) => item.id == draft.garmentId);
    final result = StudioOrder(
      fabricOptions: draft.fabricOptions,
      garmentSpecs: [
        garment,
        for (final id in garment.components)
          garments.firstWhere((g) => g.id == id),
      ],
      currency: draft.currency,
      id: 'ORD-${_nextOrder++}',
      customerId: draft.customerId!,
      garmentId: garment.id,
      itemName: garment.name,
      createdAt: DateTime.now(),
      dueDate: draft.dueDate!,
      priceCents: draft.priceCents!,
      paidCents: draft.depositCents,
      measurements: draft.measurements,
      notes: draft.notes.trim(),
    );
    _orders.insert(0, result);
    _submittedDrafts[draft.id] = result.id;
    _drafts.removeWhere((item) => item.id == draft.id);
    final index = _customers.indexWhere((item) => item.id == draft.customerId);
    if (draft.measurements.isNotEmpty) {
      _customers[index] = _customers[index].withMeasurements(
        draft.measurements,
      );
    }
    notifyListeners();
    return result;
  }

  @override
  Future<void> changeOrderStage(String id, OrderStage stage) async {
    final current = order(id);
    if (current == null) {
      throw const BusinessException('This order is no longer available.');
    }
    if (current.stage == stage) return;
    if (!allowedOrderStages(current.stage).contains(stage)) {
      throw const BusinessException('This status change is not available.');
    }
    _orders[_orders.indexOf(current)] = current.copyWith(stage: stage);
    notifyListeners();
  }

  @override
  Future<void> recordPayment(
    String orderId,
    int amountCents, {
    String? operationId,
  }) async {
    if (operationId != null && _paymentRequests.containsKey(operationId)) {
      if (_paymentRequests[operationId] != (orderId, amountCents)) {
        throw const BusinessException(
          'This payment reference was already used for a different amount.',
        );
      }
      return;
    }
    final current = order(orderId);
    if (current == null) {
      throw const BusinessException('This order is no longer available.');
    }
    if (current.stage == OrderStage.cancelled) {
      throw const BusinessException(
        'Payments cannot be recorded against a cancelled order.',
      );
    }
    if (amountCents <= 0 || amountCents > current.balanceCents) {
      throw const BusinessException(
        'Enter an amount greater than zero and no more than the outstanding balance.',
      );
    }
    _orders[_orders.indexOf(current)] = current.copyWith(
      paidCents: current.paidCents + amountCents,
    );
    if (operationId != null) {
      _paymentRequests[operationId] = (orderId, amountCents);
    }
    notifyListeners();
  }
}

List<OrderStage> allowedOrderStages(OrderStage stage) => switch (stage) {
  OrderStage.inProgress => [OrderStage.ready, OrderStage.cancelled],
  OrderStage.ready => [
    OrderStage.inProgress,
    OrderStage.delivered,
    OrderStage.cancelled,
  ],
  OrderStage.delivered || OrderStage.cancelled => [],
};
void validateOrderDraft(OrderDraft draft, BusinessRepository repository) {
  if (draft.customerId == null ||
      repository.customer(draft.customerId!) == null) {
    throw const BusinessException('Choose an existing customer.');
  }
  final garment = repository.garments
      .where((item) => item.id == draft.garmentId)
      .firstOrNull;
  if (garment == null || garment.archived) {
    throw const BusinessException('Choose an active garment.');
  }
  for (final key in garment.requiredMeasurements) {
    final value = draft.measurements[key];
    if (value == null ||
        !value.isFinite ||
        value < 0 ||
        (value == 0 &&
            !RegExp(
              r'(^|_)(sleeveLength|frontNeck|backNeck)$',
            ).hasMatch(key)) ||
        value > 400) {
      throw BusinessException(
        'Enter a valid ${garment.label(key).toLowerCase()} measurement in inches.',
      );
    }
  }
  if (draft.priceCents == null ||
      draft.priceCents! <= 0 ||
      draft.priceCents! > 9999999999) {
    throw const BusinessException(
      'Enter a valid order price greater than zero.',
    );
  }
  if (draft.depositCents < 0 || draft.depositCents > draft.priceCents!) {
    throw const BusinessException('The deposit cannot exceed the order price.');
  }
  final today = DateTime.now();
  if (draft.dueDate == null ||
      draft.dueDate!.isBefore(DateTime(today.year, today.month, today.day))) {
    throw const BusinessException('Choose today or a future delivery date.');
  }
}

final previewRepository = DemoBusinessRepository();

class StudioScope extends InheritedNotifier<BusinessRepository> {
  const StudioScope({
    super.key,
    required BusinessRepository repository,
    required super.child,
  }) : super(notifier: repository);
  static BusinessRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioScope>()?.notifier ??
      previewRepository;
}

mixin LocalStudioOperations on BusinessRepository {
  @override
  Future<ReservationPage> loadReservations(String id, {String? cursor}) async {
    final all =
        _allocations.entries
            .where((e) => e.key.startsWith('$id/') && e.value > 0)
            .map(
              (e) => (
                orderId: e.key.substring(id.length + 1),
                quantityMilli: e.value,
              ),
            )
            .toList()
          ..sort((a, b) => a.orderId.compareTo(b.orderId));
    final rows = all
        .where((e) => cursor == null || e.orderId.compareTo(cursor) > 0)
        .take(25)
        .toList();
    return ReservationPage(rows, rows.length == 25 ? rows.last.orderId : null);
  }

  final _materials = <StudioMaterial>[];
  final _suppliers = <Supplier>[];
  final _movements = <String, List<StockMovement>>{};
  final _allocations = <String, int>{};
  final _stockRequests = <String, String>{};
  BusinessProfile? _profile;
  @override
  List<StudioMaterial> get materials => List.unmodifiable(_materials);
  @override
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  @override
  BusinessProfile get businessProfile =>
      _profile ?? BusinessProfile(legalName: studioName);
  @override
  Future<void> saveProfile(BusinessProfile value) async {
    _profile = value;
    notifyListeners();
  }

  @override
  Future<void> saveSupplier(Supplier value) async {
    _suppliers.removeWhere((v) => v.id == value.id);
    _suppliers.add(value);
    notifyListeners();
  }

  @override
  Future<void> saveMaterial(StudioMaterial value) async {
    final old = _materials.where((m) => m.id == value.id).firstOrNull;
    if (old != null && old.unit != value.unit) {
      throw const BusinessException('A material’s unit cannot change.');
    }
    if (value.archived &&
        old != null &&
        (old.quantityMilli > 0 || old.reservedMilli > 0)) {
      throw const BusinessException('Use remaining stock before archiving.');
    }
    if (value.supplierId != null &&
        !_suppliers.any(
          (s) =>
              s.id == value.supplierId &&
              (!s.archived || old?.supplierId == s.id),
        )) {
      throw const BusinessException('Choose an active supplier.');
    }
    _materials.removeWhere((m) => m.id == value.id);
    _materials.add(
      StudioMaterial.fromJson({
        ...value.toJson(),
        'quantityMilli': old?.quantityMilli ?? 0,
        'reservedMilli': old?.reservedMilli ?? 0,
      }),
    );
    notifyListeners();
  }

  @override
  Future<void> moveStock(
    String id, {
    required String requestId,
    required String kind,
    required int quantityMilli,
    String? orderId,
    String note = '',
  }) async {
    final fingerprint = '$kind/$quantityMilli/$orderId/$note';
    final key = '$id/$requestId';
    if (_stockRequests.containsKey(key)) {
      if (_stockRequests[key] != fingerprint) {
        throw const BusinessException(
          'This movement reference was already used.',
        );
      }
      return;
    }
    final material = _materials.where((m) => m.id == id).firstOrNull;
    if (material == null || material.archived) {
      throw const BusinessException('Choose an active material.');
    }
    if (quantityMilli <= 0 || quantityMilli > 1000000000) {
      throw const BusinessException('Enter a valid quantity.');
    }
    final linked = ['reserve', 'release', 'useReserved'].contains(kind);
    final orderValue = orderId == null ? null : order(orderId);
    if (linked && orderValue == null) {
      throw const BusinessException('Choose an order.');
    }
    if (kind == 'reserve' &&
        [
          OrderStage.cancelled,
          OrderStage.delivered,
        ].contains(orderValue!.stage)) {
      throw const BusinessException('Closed orders cannot reserve stock.');
    }
    var stock = material.quantityMilli, reserved = material.reservedMilli;
    final allocationKey = '$id/$orderId';
    var allocation = _allocations[allocationKey] ?? 0;
    switch (kind) {
      case 'receive':
        stock += quantityMilli;
      case 'use':
        stock -= quantityMilli;
      case 'reserve':
        reserved += quantityMilli;
        allocation += quantityMilli;
      case 'release':
        reserved -= quantityMilli;
        allocation -= quantityMilli;
      case 'useReserved':
        stock -= quantityMilli;
        reserved -= quantityMilli;
        allocation -= quantityMilli;
      default:
        throw const BusinessException('Choose a stock movement.');
    }
    if (stock < 0 ||
        reserved < 0 ||
        reserved > stock ||
        allocation < 0 ||
        stock > 1000000000) {
      throw const BusinessException(
        'There is not enough available or reserved stock.',
      );
    }
    _allocations[allocationKey] = allocation;
    _stockRequests[key] = fingerprint;
    _materials.removeWhere((m) => m.id == id);
    _materials.add(
      StudioMaterial.fromJson({
        ...material.toJson(),
        'quantityMilli': stock,
        'reservedMilli': reserved,
      }),
    );
    (_movements[id] ??= []).insert(
      0,
      StockMovement(
        id: requestId,
        kind: kind,
        quantityMilli: quantityMilli,
        createdAt: DateTime.now().toIso8601String(),
        note: note,
        orderId: orderId,
      ),
    );
    notifyListeners();
  }

  @override
  Future<MovementPage> loadMovements(String id, {String? cursor}) async {
    final all = _movements[id] ?? [];
    final offset = cursor == null
        ? 0
        : all.indexWhere((m) => m.id == cursor) + 1;
    final rows = all.skip(offset).take(25).toList();
    return MovementPage(
      rows,
      offset + rows.length < all.length ? rows.last.id : null,
    );
  }
}
