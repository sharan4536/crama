class Supplier {
  final String id, name, phone, email, notes;
  final bool archived;
  const Supplier({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.notes = '',
    this.archived = false,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'notes': notes,
    'archived': archived,
  };
  factory Supplier.fromJson(Map<String, dynamic> v) => Supplier(
    id: v['id'],
    name: v['name'],
    phone: v['phone'] ?? '',
    email: v['email'] ?? '',
    notes: v['notes'] ?? '',
    archived: v['archived'] == true,
  );
}

class StudioMaterial {
  final String currency;
  final String id, name, sku, unit;
  final String? supplierId;
  final int quantityMilli, reservedMilli, minimumMilli, costCents;
  final bool archived;
  const StudioMaterial({
    this.currency = 'USD',
    required this.id,
    required this.name,
    this.sku = '',
    this.unit = 'm',
    this.supplierId,
    this.quantityMilli = 0,
    this.reservedMilli = 0,
    this.minimumMilli = 0,
    this.costCents = 0,
    this.archived = false,
  });
  int get availableMilli => quantityMilli - reservedMilli;
  bool get lowStock => availableMilli <= minimumMilli;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sku': sku,
    'unit': unit,
    'currency': currency,
    'supplierId': supplierId,
    'quantityMilli': quantityMilli,
    'reservedMilli': reservedMilli,
    'minimumMilli': minimumMilli,
    'costCents': costCents,
    'archived': archived,
  };
  factory StudioMaterial.fromJson(Map<String, dynamic> v) => StudioMaterial(
    currency: v['currency'] ?? 'USD',
    id: v['id'],
    name: v['name'],
    sku: v['sku'] ?? '',
    unit: v['unit'],
    supplierId: v['supplierId'],
    quantityMilli: v['quantityMilli'] ?? 0,
    reservedMilli: v['reservedMilli'] ?? 0,
    minimumMilli: v['minimumMilli'] ?? 0,
    costCents: v['costCents'] ?? 0,
    archived: v['archived'] == true,
  );
}

class BusinessProfile {
  final String legalName, address, phone, email, taxId;
  const BusinessProfile({
    this.legalName = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.taxId = '',
  });
  Map<String, dynamic> toJson() => {
    'legalName': legalName,
    'address': address,
    'phone': phone,
    'email': email,
    'taxId': taxId,
  };
  factory BusinessProfile.fromJson(Map<String, dynamic> v) => BusinessProfile(
    legalName: v['legalName'] ?? '',
    address: v['address'] ?? '',
    phone: v['phone'] ?? '',
    email: v['email'] ?? '',
    taxId: v['taxId'] ?? '',
  );
}

class StockMovement {
  final String id, kind, note, createdAt;
  final String? orderId;
  final int quantityMilli;
  const StockMovement({
    required this.id,
    required this.kind,
    required this.quantityMilli,
    required this.createdAt,
    this.note = '',
    this.orderId,
  });
  factory StockMovement.fromJson(Map<String, dynamic> v) => StockMovement(
    id: v['id'],
    kind: v['kind'],
    quantityMilli: v['quantityMilli'],
    createdAt: v['createdAt'],
    note: v['note'] ?? '',
    orderId: v['orderId'],
  );
}

class MovementPage {
  final List<StockMovement> rows;
  final String? nextCursor;
  const MovementPage(this.rows, this.nextCursor);
}

class ReservationPage {
  final List<({String orderId, int quantityMilli})> rows;
  final String? nextCursor;
  const ReservationPage(this.rows, this.nextCursor);
}

String formatQuantity(int milli) =>
    (milli / 1000).toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
int? parseQuantity(String value) {
  if (!RegExp(r'^\d{1,7}(?:\.\d{1,3})?$').hasMatch(value.trim())) return null;
  final parts = value.trim().split('.');
  final amount =
      int.parse(parts[0]) * 1000 +
      int.parse((parts.length == 1 ? '' : parts[1]).padRight(3, '0'));
  return amount <= 1000000000 ? amount : null;
}
