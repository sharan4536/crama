import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'business_models.dart';
import 'business_repository.dart';
import 'firebase_auth_api.dart';
import 'operations_models.dart';
import 'finance_models.dart';

class FirebaseApiException extends BusinessException {
  final int status;
  const FirebaseApiException(super.message, this.status);
}

class FirebaseApiClient {
  final FirebaseAuthApi auth;
  final http.Client client;
  FirebaseApiClient(this.auth, {http.Client? client})
    : client = client ?? http.Client();
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final base = auth.config.validateUrl(auth.config.apiUrl);
    final uri = base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/$'), '')}/$path',
      queryParameters: query,
    );
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Authorization': 'Bearer ${await auth.token()}',
        'Content-Type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await client.send(request).timeout(const Duration(seconds: 30)),
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode == 304) return null;
    if (response.statusCode >= 400) {
      if (response.statusCode == 401) {
        auth.signOut();
        throw const BusinessException(
          'Your session has expired. Sign in again.',
        );
      }
      String message =
          'The server could not complete this operation. Please try again.';
      try {
        message =
            (jsonDecode(response.body) as Map)['error'] as String? ?? message;
      } catch (_) {
        /* HTML proxy errors are not user messages. */
      }
      throw FirebaseApiException(message, response.statusCode);
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }

  void close() => client.close();
}

class FirebaseBusinessRepository extends BusinessRepository {
  final FirebaseApiClient api;
  final String workspaceId;
  String workspaceName;
  final void Function()? chooseWorkspace;
  @override
  void Function()? get onSwitchWorkspace => chooseWorkspace;
  List<Customer> _customers = [];
  List<StudioOrder> _orders = [];
  List<OrderDraft> _drafts = [];
  List<StudioMaterial> _materials = [];
  List<Supplier> _suppliers = [];
  BusinessProfile _profile = const BusinessProfile();
  final _records = <String, List<Map<String, dynamic>>>{};
  Map<String, dynamic>? _financeSettings;
  Map<String, dynamic> _entitlements = {};
  @override
  bool get subscriptionRequired =>
      _entitlements['subscriptionRequired'] == true;
  @override
  bool get canWriteBusiness => _entitlements['canWrite'] != false;
  @override
  List<Map<String, dynamic>> records(String collection) => List.unmodifiable(
    (_records[collection] ?? []).map(
      (v) => Map<String, dynamic>.unmodifiable(v),
    ),
  );
  @override
  Map<String, dynamic> get financeSettings =>
      Map.unmodifiable(_financeSettings ?? defaultFinanceSettings(currency));
  @override
  Future<Map<String, dynamic>> businessAction(
    String method,
    String path, [
    Map<String, dynamic> body = const {},
  ]) async {
    if (path == 'join') {
      return Map<String, dynamic>.from(
        await api.request(method, 'workspaces/join', body: body),
      );
    }
    final result = await api.request(
      method,
      '$_path/$path',
      body: method == 'GET' ? null : body,
    );
    if (method != 'GET' &&
        !path.endsWith('/preview') &&
        !['ai', 'subscription'].any((prefix) => path.startsWith(prefix))) {
      await _reloadAfterWrite();
    }
    return Map<String, dynamic>.from(result ?? {});
  }

  String _role = 'staff', _currency = 'USD';
  @override
  List<StudioMaterial> get materials => List.unmodifiable(_materials);
  @override
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  @override
  BusinessProfile get businessProfile => _profile;
  @override
  String get memberRole => _role;
  @override
  String get currency => _currency;
  int? _revision;
  Map<String, int> _collectionRevisions = {};
  Timer? _poller;
  Future<void>? _refreshing;
  bool _disposed = false;
  bool _started = false, _foreground = true;
  int _failedRefreshes = 0;
  DateTime? lastSyncedAt;
  String? syncError;
  FirebaseBusinessRepository({
    required this.api,
    required this.workspaceId,
    required this.workspaceName,
    this.chooseWorkspace,
  });
  String get _path => 'workspaces/${Uri.encodeComponent(workspaceId)}';
  @override
  bool get isDemo => false;
  @override
  String get studioName => workspaceName;
  @override
  String? get syncStatus => syncError ?? 'Connected · syncs every minute';
  @override
  void Function()? get onSignOut => api.auth.signOut;
  @override
  List<Customer> get customers => List.unmodifiable(_customers);
  @override
  List<StudioOrder> get orders => List.unmodifiable(_orders);
  @override
  List<OrderDraft> get drafts => List.unmodifiable(_drafts);
  @override
  Customer? customer(String id) =>
      _customers.where((value) => value.id == id).firstOrNull;
  @override
  StudioOrder? order(String id) =>
      _orders.where((value) => value.id == id).firstOrNull;
  @override
  OrderDraft? draft(String id) =>
      _drafts.where((value) => value.id == id).firstOrNull;
  Future<void> start() async {
    await refresh();
    if (_disposed) return;
    _started = true;
    _scheduleRefresh();
  }

  void setForeground(bool foreground) {
    if (_foreground == foreground || _disposed) return;
    _foreground = foreground;
    _poller?.cancel();
    if (_foreground && _started) unawaited(_poll());
  }

  void _scheduleRefresh() {
    _poller?.cancel();
    if (_disposed || !_started || !_foreground) return;
    final seconds = (60 * (1 << _failedRefreshes.clamp(0, 4))).clamp(60, 600);
    _poller = Timer(Duration(seconds: seconds), () => unawaited(_poll()));
  }

  Future<void> _poll() async {
    try {
      await refresh();
    } catch (_) {
      /* Keep cached data; back off retries. */
    }
    _scheduleRefresh();
  }

  Future<void> refresh() async {
    if (_refreshing != null) return _refreshing!;
    final future = _load();
    _refreshing = future;
    try {
      await future;
    } finally {
      _refreshing = null;
    }
  }

  Future<void> _load() async {
    try {
      final result = await api.request(
        'GET',
        '$_path/snapshot',
        query: _revision == null
            ? null
            : {
                'revision': '$_revision',
                'role': _role,
                'billingPolicy': '$subscriptionRequired',
                for (final entry in _collectionRevisions.entries)
                  '${entry.key}Revision': '${entry.value}',
              },
      );
      if (_disposed) return;
      if (result != null) {
        final data = Map<String, dynamic>.from(result as Map);
        for (final key in financeCollections) {
          if (data.containsKey(key)) {
            final changed = (data[key] as List)
                .map((v) => Map<String, dynamic>.from(v))
                .toList();
            if ((data['deltas'] as List? ?? []).contains(key)) {
              final merged = {
                for (final row in _records[key] ?? <Map<String, dynamic>>[])
                  row['id']: row,
                for (final row in changed) row['id']: row,
              };
              _records[key] = merged.values.toList();
            } else {
              _records[key] = changed;
            }
          }
        }
        if (data.containsKey('materials')) {
          _materials = (data['materials'] as List)
              .map((v) => StudioMaterial.fromJson(Map<String, dynamic>.from(v)))
              .toList();
        }
        if (data.containsKey('suppliers')) {
          _suppliers = (data['suppliers'] as List)
              .map((v) => Supplier.fromJson(Map<String, dynamic>.from(v)))
              .toList();
        }
        final workspace = Map<String, dynamic>.from(data['workspace']);
        _entitlements = Map<String, dynamic>.from(
          workspace['entitlements'] as Map? ?? {},
        );
        _financeSettings = workspace['financeSettings'] == null
            ? null
            : Map<String, dynamic>.from(workspace['financeSettings']);
        _profile = BusinessProfile.fromJson(
          Map<String, dynamic>.from(
            workspace['profile'] ?? {'legalName': workspace['name']},
          ),
        );
        _role = workspace['memberRole'] as String? ?? 'staff';
        _currency = workspace['currency'] as String? ?? 'USD';
        if (data.containsKey('customers')) {
          _customers =
              (data['customers'] as List)
                  .map(
                    (value) => Customer.fromJson(
                      Map<String, dynamic>.from(value as Map),
                    ),
                  )
                  .toList()
                ..sort((a, b) => a.name.compareTo(b.name));
        }
        if (data.containsKey('orders')) {
          _orders =
              (data['orders'] as List)
                  .map(
                    (value) => StudioOrder.fromJson(
                      Map<String, dynamic>.from(value as Map),
                    ),
                  )
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        }
        if (data.containsKey('drafts')) {
          _drafts =
              (data['drafts'] as List)
                  .map(
                    (value) => OrderDraft.fromJson(
                      Map<String, dynamic>.from(value as Map),
                    ),
                  )
                  .toList()
                ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        }
        _revision = (data['workspace'] as Map)['revision'] as int;
        _collectionRevisions = Map<String, int>.from(
          (data['workspace'] as Map)['collectionRevisions'] as Map? ?? {},
        );
        workspaceName = (data['workspace'] as Map)['name'] as String;
      }
      lastSyncedAt = DateTime.now();
      final recovered = syncError != null;
      syncError = null;
      _failedRefreshes = 0;
      if (result != null || recovered) notifyListeners();
    } catch (error) {
      if (!_disposed && error is FirebaseApiException && error.status == 403) {
        _customers = [];
        _orders = [];
        _drafts = [];
        _materials = [];
        _suppliers = [];
        _records.clear();
        notifyListeners();
        if (chooseWorkspace != null) {
          chooseWorkspace!();
        } else {
          api.auth.signOut();
        }
      }
      if (!_disposed) {
        syncError = 'Sync unavailable. Reconnect before saving changes.';
        _failedRefreshes++;
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> _reloadAfterWrite() async {
    if (_refreshing != null) await _refreshing;
    await refresh();
  }

  @override
  Future<void> saveProfile(BusinessProfile value) async {
    final result = await api.request(
      'PUT',
      '$_path/profile',
      body: value.toJson(),
    );
    _profile = BusinessProfile.fromJson(Map<String, dynamic>.from(result));
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> saveSupplier(Supplier value) async {
    final result = await api.request(
      'PUT',
      '$_path/suppliers/${Uri.encodeComponent(value.id)}',
      body: value.toJson(),
    );
    final saved = Supplier.fromJson(Map<String, dynamic>.from(result));
    _suppliers = [..._suppliers.where((s) => s.id != saved.id), saved];
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> saveMaterial(StudioMaterial value) async {
    final result = await api.request(
      'PUT',
      '$_path/materials/${Uri.encodeComponent(value.id)}',
      body: value.toJson(),
    );
    _storeMaterial(result);
  }

  void _storeMaterial(dynamic result) {
    final saved = StudioMaterial.fromJson(Map<String, dynamic>.from(result));
    _materials = [..._materials.where((s) => s.id != saved.id), saved];
    if (!_disposed) notifyListeners();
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
    final result = await api.request(
      'POST',
      '$_path/materials/${Uri.encodeComponent(id)}/movements',
      body: {
        'requestId': requestId,
        'kind': kind,
        'quantityMilli': quantityMilli,
        'orderId': orderId,
        'note': note,
      },
    );
    _storeMaterial(result);
  }

  @override
  Future<MovementPage> loadMovements(String id, {String? cursor}) async {
    final result = await api.request(
      'GET',
      '$_path/materials/${Uri.encodeComponent(id)}/movements',
      query: cursor == null ? null : {'cursor': cursor},
    );
    return MovementPage(
      (result['movements'] as List)
          .map((v) => StockMovement.fromJson(Map<String, dynamic>.from(v)))
          .toList(),
      result['nextCursor'] as String?,
    );
  }

  @override
  Future<ReservationPage> loadReservations(String id, {String? cursor}) async {
    final result = await api.request(
      'GET',
      '$_path/materials/${Uri.encodeComponent(id)}/reservations',
      query: cursor == null ? null : {'cursor': cursor},
    );
    return ReservationPage(
      (result['reservations'] as List)
          .map(
            (v) => (
              orderId: v['orderId'] as String,
              quantityMilli: v['quantityMilli'] as int,
            ),
          )
          .toList(),
      result['nextCursor'] as String?,
    );
  }

  @override
  Future<Customer> createCustomer({
    required String name,
    required String phone,
    required String email,
    String? operationId,
  }) async {
    final result = await api.request(
      'POST',
      '$_path/customers',
      body: {
        'requestId': operationId ?? newRequestId(),
        'name': name,
        'phone': phone,
        'email': email,
      },
    );
    final customer = Customer.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
    _customers = [
      ..._customers.where((value) => value.id != customer.id),
      customer,
    ];
    if (!_disposed) notifyListeners();
    return customer;
  }

  @override
  Future<void> saveDraft(OrderDraft draft) async {
    final result = await api.request(
      'PUT',
      '$_path/drafts/${Uri.encodeComponent(draft.id)}',
      body: draft.toJson(),
    );
    final saved = OrderDraft.fromJson(Map<String, dynamic>.from(result as Map));
    _drafts = [saved, ..._drafts.where((value) => value.id != saved.id)];
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> deleteDraft(String id) async {
    await api.request('DELETE', '$_path/drafts/${Uri.encodeComponent(id)}');
    _drafts = _drafts.where((value) => value.id != id).toList();
    if (!_disposed) notifyListeners();
  }

  @override
  Future<StudioOrder> createOrder(OrderDraft draft) async {
    validateOrderDraft(draft, this);
    final result = await api.request(
      'POST',
      '$_path/orders',
      body: draft.toJson(),
    );
    final order = StudioOrder.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
    _orders = [order, ..._orders.where((value) => value.id != order.id)];
    _drafts = _drafts.where((value) => value.id != draft.id).toList();
    if (!_disposed) notifyListeners();
    return order;
  }

  @override
  Future<void> changeOrderStage(String id, OrderStage stage) async {
    await api.request(
      'PATCH',
      '$_path/orders/${Uri.encodeComponent(id)}',
      body: {'stage': stage.name},
    );
    await _reloadAfterWrite();
  }

  @override
  Future<void> recordPayment(
    String orderId,
    int amountCents, {
    String? operationId,
  }) async {
    await api.request(
      'POST',
      '$_path/orders/${Uri.encodeComponent(orderId)}/payments',
      body: {
        'requestId': operationId ?? newRequestId(),
        'amountCents': amountCents,
      },
    );
    await _reloadAfterWrite();
  }

  @override
  void dispose() {
    _disposed = true;
    _poller?.cancel();
    api.close();
    super.dispose();
  }
}
