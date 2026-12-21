import 'dart:collection';
import 'dart:math';

part 'garment_catalogue.g.dart';

const measurementLabels = garmentMeasurementLabels;

enum OrderStage {
  inProgress('In progress'),
  ready('Ready for pickup'),
  delivered('Delivered'),
  cancelled('Cancelled');

  final String label;
  const OrderStage(this.label);
}

class Customer {
  final String id, name, phone, email;
  final Map<String, double> measurements;
  Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    Map<String, double> measurements = const {},
  }) : measurements = UnmodifiableMapView(Map.of(measurements));
  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((part) => part[0])
      .join()
      .toUpperCase();
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'measurements': measurements,
  };
  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    email: json['email'] as String,
    measurements: numberMap(json['measurements']),
  );
  Customer withMeasurements(Map<String, double> values) => Customer(
    id: id,
    name: name,
    phone: phone,
    email: email,
    measurements: values,
  );
}

class Garment {
  final String id, name, category, description;
  final int priceCents;
  final List<String> requiredMeasurements;
  final List<String> variants, components, workflow;
  final Map<String, String> labels;
  final String recipe;
  final String? currency;
  final bool archived;
  const Garment({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.priceCents,
    required this.requiredMeasurements,
    this.variants = const ['Regular'],
    this.components = const [],
    this.workflow = const ['Cutting', 'Stitching', 'Fitting', 'Finishing'],
    this.labels = const {},
    this.recipe = 'unsupported',
    this.currency,
    this.archived = false,
  });
  String label(String key) => labels[key] ?? measurementLabels[key] ?? key;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'description': description,
    'priceCents': priceCents,
    'measurements': requiredMeasurements,
    'variants': variants,
    'components': components,
    'recipe': recipe,
    'labels': labels,
    'workflow': workflow,
    'currency': currency,
    'archived': archived,
  };
  factory Garment.fromJson(Map<String, dynamic> j) => Garment(
    id: j['id'],
    name: j['name'],
    category: j['category'] ?? 'Legacy',
    description: j['description'] ?? '',
    priceCents: j['priceCents'] ?? 0,
    requiredMeasurements: List<String>.from(j['measurements'] ?? []),
    variants: List<String>.from(j['variants'] ?? ['Regular']),
    components: List<String>.from(j['components'] ?? []),
    workflow: List<String>.from(
      j['workflow'] ?? ['Cutting', 'Stitching', 'Fitting', 'Finishing'],
    ),
    labels: Map<String, String>.from(j['labels'] ?? {}),
    recipe: j['recipe'] ?? 'unsupported',
    currency: j['currency'],
    archived: j['archived'] == true,
  );
}

const garmentCatalog = <Garment>[
  Garment(
    id: 'gown-a-line',
    name: 'A-Line Silhouette',
    category: 'Bespoke Gown',
    description: 'A structured bodice with a softly flowing skirt.',
    priceCents: 420000,
    requiredMeasurements: ['chest', 'waist', 'hips', 'shoulder', 'length'],
  ),
  Garment(
    id: 'gown-mermaid',
    name: 'Mermaid Silhouette',
    category: 'Bespoke Gown',
    description: 'A close fit through the torso with a flared hem.',
    priceCents: 450000,
    requiredMeasurements: ['chest', 'waist', 'hips', 'shoulder', 'length'],
  ),
  Garment(
    id: 'gown-architectural',
    name: 'Architectural Ballgown',
    category: 'Bespoke Gown',
    description: 'A statement silhouette with geometric volume.',
    priceCents: 480000,
    requiredMeasurements: ['chest', 'waist', 'hips', 'shoulder', 'length'],
  ),
  Garment(
    id: 'tailored-suit',
    name: 'Tailored Suit',
    category: 'Tailored Suit',
    description: 'A considered fit for a two-piece tailored suit.',
    priceCents: 385000,
    requiredMeasurements: ['chest', 'waist', 'hips', 'shoulder', 'length'],
  ),
  Garment(
    id: 'leather-holdall',
    name: 'Leather Holdall',
    category: 'Leather Goods',
    description: 'A made-to-order carryall with hand-finished details.',
    priceCents: 120000,
    requiredMeasurements: [],
  ),
  Garment(
    id: 'bespoke-coat',
    name: 'Bespoke Coat',
    category: 'Outerwear',
    description: 'A fitted outer layer for the next season.',
    priceCents: 320000,
    requiredMeasurements: ['chest', 'waist', 'shoulder', 'length'],
  ),
  ...garmentMasterCatalog,
];

class StudioOrder {
  final Map<String, dynamic>? fabricOptions;
  final List<Garment> garmentSpecs;
  final String currency;
  final String? activeCheckoutId;
  final int creditedCents, refundedCents;
  final String id, customerId, garmentId, itemName, notes;
  final DateTime createdAt, dueDate;
  final OrderStage stage;
  final int priceCents, paidCents;
  final Map<String, double> measurements;
  StudioOrder({
    this.fabricOptions,
    this.garmentSpecs = const [],
    this.currency = 'USD',
    this.activeCheckoutId,
    this.creditedCents = 0,
    this.refundedCents = 0,
    required this.id,
    required this.customerId,
    required this.garmentId,
    required this.itemName,
    required this.createdAt,
    required this.dueDate,
    required this.priceCents,
    this.paidCents = 0,
    this.stage = OrderStage.inProgress,
    this.notes = '',
    Map<String, double> measurements = const {},
  }) : measurements = UnmodifiableMapView(Map.of(measurements));
  int get totalCents => priceCents - creditedCents;
  int get netPaidCents => paidCents - refundedCents;
  int get balanceCents => totalCents - netPaidCents;
  StudioOrder copyWith({OrderStage? stage, int? paidCents}) => StudioOrder(
    fabricOptions: fabricOptions,
    garmentSpecs: garmentSpecs,
    currency: currency,
    activeCheckoutId: activeCheckoutId,
    creditedCents: creditedCents,
    refundedCents: refundedCents,
    id: id,
    customerId: customerId,
    garmentId: garmentId,
    itemName: itemName,
    createdAt: createdAt,
    dueDate: dueDate,
    priceCents: priceCents,
    paidCents: paidCents ?? this.paidCents,
    stage: stage ?? this.stage,
    notes: notes,
    measurements: measurements,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'currency': currency,
    'activeCheckoutId': activeCheckoutId,
    'fabricOptions': fabricOptions,
    'garmentSpecs': garmentSpecs.map((g) => g.toJson()).toList(),
    'creditedCents': creditedCents,
    'refundedCents': refundedCents,
    'customerId': customerId,
    'garmentId': garmentId,
    'itemName': itemName,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'priceCents': priceCents,
    'paidCents': paidCents,
    'stage': stage.name,
    'notes': notes,
    'measurements': measurements,
  };
  factory StudioOrder.fromJson(Map<String, dynamic> json) => StudioOrder(
    fabricOptions: json['fabricOptions'] == null
        ? null
        : Map<String, dynamic>.from(json['fabricOptions']),
    garmentSpecs: (json['garmentSpecs'] as List? ?? [])
        .map((g) => Garment.fromJson(Map<String, dynamic>.from(g)))
        .toList(),
    currency: json['currency'] as String? ?? 'USD',
    activeCheckoutId: json['activeCheckoutId'] as String?,
    creditedCents: json['creditedCents'] as int? ?? 0,
    refundedCents: json['refundedCents'] as int? ?? 0,
    id: json['id'] as String,
    customerId: json['customerId'] as String,
    garmentId: json['garmentId'] as String,
    itemName: json['itemName'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    dueDate: DateTime.parse(json['dueDate'] as String),
    priceCents: json['priceCents'] as int,
    paidCents: json['paidCents'] as int,
    stage: OrderStage.values.byName(json['stage'] as String),
    notes: json['notes'] as String,
    measurements: numberMap(json['measurements']),
  );
}

class OrderDraft {
  final Map<String, dynamic>? fabricOptions;
  final String currency;
  final String id;
  final String? customerId, garmentId;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final Map<String, double> measurements;
  final int? priceCents;
  final int depositCents;
  final String notes;
  final int step;
  OrderDraft({
    this.fabricOptions,
    this.currency = 'USD',
    required this.id,
    required this.updatedAt,
    this.customerId,
    this.garmentId,
    this.dueDate,
    this.priceCents,
    this.depositCents = 0,
    this.notes = '',
    this.step = 0,
    Map<String, double> measurements = const {},
  }) : measurements = UnmodifiableMapView(Map.of(measurements));
  Map<String, dynamic> toJson() => {
    'id': id,
    'currency': currency,
    'updatedAt': updatedAt.toIso8601String(),
    'customerId': customerId,
    'garmentId': garmentId,
    'dueDate': dueDate?.toIso8601String(),
    'priceCents': priceCents,
    'depositCents': depositCents,
    'notes': notes,
    'step': step,
    'utcOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
    'fabricOptions': fabricOptions,
    'measurements': measurements,
  };
  factory OrderDraft.fromJson(Map<String, dynamic> json) => OrderDraft(
    fabricOptions: json['fabricOptions'] == null
        ? null
        : Map<String, dynamic>.from(json['fabricOptions']),
    currency: json['currency'] as String? ?? 'USD',
    id: json['id'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    customerId: json['customerId'] as String?,
    garmentId: json['garmentId'] as String?,
    dueDate: json['dueDate'] == null
        ? null
        : DateTime.parse(json['dueDate'] as String),
    priceCents: json['priceCents'] as int?,
    depositCents: json['depositCents'] as int,
    notes: json['notes'] as String,
    step: json['step'] as int,
    measurements: numberMap(json['measurements']),
  );
}

Map<String, double> numberMap(dynamic value) => (value as Map).map(
  (key, value) => MapEntry(key as String, (value as num).toDouble()),
);
String formatMoney(int cents, {String currency = 'USD'}) {
  final absolute = cents.abs();
  final whole = (absolute ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
  final prefix = currency == 'USD' ? '\$' : '$currency ';
  return '${cents < 0 ? '-' : ''}$prefix$whole.${(absolute % 100).toString().padLeft(2, '0')}';
}

int? parseMoney(String text) {
  final value = text.trim();
  if (!RegExp(r'^\d{1,8}(?:\.\d{1,2})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  return int.parse(parts[0]) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0')));
}

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String newRequestId() {
  final random = Random.secure();
  // Byte-sized bounds also work with JavaScript's 32-bit shift semantics.
  final entropy = List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  return '${DateTime.now().microsecondsSinceEpoch}-$entropy';
}
