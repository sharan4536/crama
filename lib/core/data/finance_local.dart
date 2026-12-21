import 'business_repository.dart';
import 'business_models.dart';
import 'finance_models.dart';

/// Session-only demo bookkeeping. Production authorization and arithmetic live in the API.
class LocalFinanceStore {
  final _rows = <String, List<Map<String, dynamic>>>{};
  Map<String, dynamic>? settings;
  int _invoiceNumber = 1;
  int _saleNumber = 1;

  void seedRetailSkus(String currency) {
    final now = DateTime.now().toIso8601String();
    _rows['retail_skus'] = [
      {
        'id': 'sku-linen-shirt-m',
        'skuCode': 'CR-LS-IVR-M',
        'name': 'Ivory Linen Camp Shirt',
        'category': 'Shirts',
        'size': 'M',
        'color': 'Ivory',
        'brand': 'CRAMA Ready-to-Wear',
        'costCents': 5200,
        'priceCents': 12500,
        'currency': currency,
        'stockQty': 8,
        'minStockQty': 3,
        'archived': false,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'id': 'sku-wool-trousers-32',
        'skuCode': 'CR-WT-MDN-32',
        'name': 'Midnight Wool Trousers',
        'category': 'Trousers',
        'size': '32',
        'color': 'Midnight',
        'brand': 'CRAMA Ready-to-Wear',
        'costCents': 9800,
        'priceCents': 24000,
        'currency': currency,
        'stockQty': 5,
        'minStockQty': 2,
        'archived': false,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'id': 'sku-silk-scarf-os',
        'skuCode': 'CR-SS-EMR-OS',
        'name': 'Emerald Silk Scarf',
        'category': 'Accessories',
        'size': 'Free Size',
        'color': 'Emerald',
        'brand': 'CRAMA Atelier',
        'costCents': 3000,
        'priceCents': 8500,
        'currency': currency,
        'stockQty': 2,
        'minStockQty': 3,
        'archived': false,
        'createdAt': now,
        'updatedAt': now,
      },
    ];
  }

  List<Map<String, dynamic>> records(String key) => List.unmodifiable(
    (_rows[key] ?? []).map((v) => Map<String, dynamic>.unmodifiable(v)),
  );
  Never _fail(String message) => throw BusinessException(message);
  int _money(dynamic value) {
    if (value is! int || value < 0 || value > 9999999999) {
      _fail('Enter a valid amount.');
    }
    return value;
  }

  Map<String, dynamic>? _find(String key, String id) =>
      (_rows[key] ?? []).where((r) => r['id'] == id).firstOrNull;
  Map<String, dynamic> _save(String key, Map<String, dynamic> value) {
    final rows = _rows[key] ??= [];
    rows.removeWhere((r) => r['id'] == value['id']);
    rows.add(value);
    return value;
  }

  Future<Map<String, dynamic>> action(
    BusinessRepository repo,
    String method,
    String path,
    Map<String, dynamic> body,
  ) async {
    final parts = path.split('/'), entity = parts.first;
    if (method == 'PUT' && entity == 'garments' && parts.length == 2) {
      if (repo.memberRole != 'owner') {
        _fail('Only the owner can change garments.');
      }
      return _save('garments', {
        ...body,
        'id': parts[1],
        'currency': repo.currency,
      });
    }
    if (method == 'GET' && entity == 'team-members') {
      return {
        'members': [
          {'id': 'demo-owner', 'role': 'owner', 'email': 'Demo owner'},
        ],
      };
    }
    if (method == 'GET' && entity == 'integrations') {
      return {
        'paymentsConfigured': false,
        'aiConfigured': false,
        'plans': [],
        'subscription': {'status': 'unconfigured'},
      };
    }
    if (['ai', 'checkout', 'subscription'].contains(entity)) {
      _fail(
        'Live integrations require a connected workspace and configured provider.',
      );
    }
    final now = DateTime.now().toIso8601String();
    if (entity == 'retail_sales' && method == 'POST' && parts.length == 1) {
      final requestId = (body['requestId'] as String? ?? '').trim();
      if (requestId.isEmpty) _fail('Invalid sale reference.');
      final old = _find(entity, requestId);
      if (old != null) return old;
      final rawItems = body['items'];
      if (rawItems is! List || rawItems.isEmpty) {
        _fail('Add at least one item to complete the sale.');
      }
      final customerId = body['customerId'] as String?;
      final customer = customerId == null ? null : repo.customer(customerId);
      if (customerId != null && customer == null) {
        _fail('Selected customer was not found.');
      }
      final discountCents = _money(body['discountCents'] ?? 0);
      final paymentMethod = body['paymentMethod'] as String? ?? 'cash';
      if (!['cash', 'card', 'upi', 'split', 'other'].contains(paymentMethod)) {
        _fail('Choose a valid payment method.');
      }
      final pricedItems = <Map<String, dynamic>>[];
      final updates = <Map<String, dynamic>>[];
      final seen = <String>{};
      for (final raw in rawItems) {
        final item = Map<String, dynamic>.from(raw as Map);
        final skuId = item['skuId'] as String;
        if (!seen.add(skuId)) {
          _fail('Combine duplicate SKU lines before checkout.');
        }
        final qty = item['qty'];
        if (qty is! int || qty < 1 || qty > 10000) {
          _fail('Quantity is invalid.');
        }
        final sku = _find('retail_skus', skuId);
        if (sku == null || sku['archived'] == true) {
          _fail('One of the selected items is unavailable.');
        }
        if (sku['currency'] != repo.currency) {
          _fail(
            '${sku['name']} is priced in ${sku['currency']}; studio currency is ${repo.currency}.',
          );
        }
        final available = sku['stockQty'] as int? ?? 0;
        if (available < qty) {
          _fail(
            'Only $available in stock for ${sku['name']} (${sku['size']}).',
          );
        }
        final unitPrice = sku['priceCents'] as int;
        pricedItems.add({
          'skuId': skuId,
          'skuCode': sku['skuCode'],
          'name': sku['name'],
          'size': sku['size'],
          'color': sku['color'],
          'qty': qty,
          'unitPriceCents': unitPrice,
          'lineTotalCents': unitPrice * qty,
        });
        updates.add({...sku, 'stockQty': available - qty, 'updatedAt': now});
      }
      final grossCents = pricedItems.fold<int>(
        0,
        (s, it) => s + (it['lineTotalCents'] as int),
      );
      if (discountCents >= grossCents) {
        _fail('Discount must be less than the item subtotal.');
      }
      final totalCents = grossCents - discountCents;
      final rate = settings?['taxMode'] == 'inclusive'
          ? settings!['taxBps'] as int
          : 0;
      final tax = inclusiveTaxParts(totalCents, rate);
      for (final u in updates) {
        _save('retail_skus', u);
      }
      return _save(entity, {
        'id': requestId,
        'receiptNumber': 'POS-${(_saleNumber++).toString().padLeft(5, '0')}',
        'customerId': customerId,
        'customerName': customer?.name ?? 'Walk-in customer',
        'items': pricedItems,
        'currency': repo.currency,
        'grossCents': grossCents,
        'discountCents': discountCents,
        'subtotalCents': tax.subtotalCents,
        'taxCents': tax.taxCents,
        'totalCents': totalCents,
        'taxBps': rate,
        'taxLabel': settings?['taxLabel'] ?? 'Tax',
        'taxMode': settings?['taxMode'] ?? 'none',
        'paymentMethod': paymentMethod,
        'paidCents': totalCents,
        'returnedCents': 0,
        'returnedQtyBySku': <String, int>{},
        'seller': repo.businessProfile.toJson(),
        'status': 'completed',
        'notes': body['notes'] ?? '',
        'createdAt': now,
      });
    }
    if (entity == 'retail_returns' && method == 'POST' && parts.length == 1) {
      final requestId = (body['requestId'] as String? ?? '').trim();
      if (requestId.isEmpty) _fail('Invalid return reference.');
      final old = _find(entity, requestId);
      if (old != null) return old;
      final sale = _find('retail_sales', body['saleId'] as String? ?? '');
      if (sale == null) _fail('Original sale receipt was not found.');
      final kind = body['kind'] as String? ?? '';
      if (!['return', 'exchange'].contains(kind)) {
        _fail('Choose return or exchange.');
      }
      final reason = (body['reason'] as String? ?? '').trim();
      if (reason.isEmpty) _fail('Enter a reason.');
      final rawReturned = body['returnedItems'] as List? ?? [];
      final rawReplacement = body['replacementItems'] as List? ?? [];
      if (rawReturned.isEmpty) _fail('Select at least one item to return.');
      if (kind == 'return' && rawReplacement.isNotEmpty) {
        _fail('A return cannot include replacement items; use exchange.');
      }
      if (kind == 'exchange' && rawReplacement.isEmpty) {
        _fail('Choose at least one replacement item for an exchange.');
      }
      final saleItems = (sale['items'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final returnedQtyBySku = Map<String, int>.from(
        sale['returnedQtyBySku'] as Map? ?? {},
      );
      final stockDelta = <String, int>{};
      final returnedDetails = <Map<String, dynamic>>[];
      var returnedGross = 0;
      for (final raw in rawReturned) {
        final item = Map<String, dynamic>.from(raw as Map);
        final skuId = item['skuId'] as String;
        final qty = item['qty'] as int? ?? 0;
        final restock = item['restock'] != false;
        final soldLine = saleItems
            .where((it) => it['skuId'] == skuId)
            .firstOrNull;
        if (soldLine == null) {
          _fail('Returned item was not part of this sale.');
        }
        final already = returnedQtyBySku[skuId] ?? 0;
        final soldQty = soldLine['qty'] as int;
        if (qty < 1 || already + qty > soldQty) {
          _fail(
            'Cannot return $qty × ${soldLine['name']}; only ${soldQty - already} remaining.',
          );
        }
        returnedQtyBySku[skuId] = already + qty;
        final lineGross = (soldLine['unitPriceCents'] as int) * qty;
        returnedGross += lineGross;
        returnedDetails.add({
          ...soldLine,
          'qty': qty,
          'lineTotalCents': lineGross,
          'restock': restock,
        });
        if (restock) stockDelta[skuId] = (stockDelta[skuId] ?? 0) + qty;
      }
      final saleTotal = sale['totalCents'] as int;
      final grossTotal = sale['grossCents'] as int? ?? saleTotal;
      final remainingReturnable =
          saleTotal - (sale['returnedCents'] as int? ?? 0);
      final allReturned = saleItems.every(
        (it) => (returnedQtyBySku[it['skuId']] ?? 0) >= (it['qty'] as int),
      );
      final returnedTotalCents = allReturned
          ? remainingReturnable
          : ((returnedGross * saleTotal) / grossTotal).round().clamp(
              0,
              remainingReturnable,
            );
      final replacementDetails = <Map<String, dynamic>>[];
      var replacementTotalCents = 0;
      for (final raw in rawReplacement) {
        final item = Map<String, dynamic>.from(raw as Map);
        final skuId = item['skuId'] as String;
        final qty = item['qty'] as int? ?? 0;
        final sku = _find('retail_skus', skuId);
        if (sku == null || sku['archived'] == true || qty < 1) {
          _fail('Selected replacement SKU is unavailable.');
        }
        if (sku['currency'] != sale['currency']) {
          _fail(
            '${sku['name']} currency (${sku['currency']}) does not match sale currency (${sale['currency']}).',
          );
        }
        final unitPrice = sku['priceCents'] as int;
        replacementTotalCents += unitPrice * qty;
        replacementDetails.add({
          'skuId': skuId,
          'skuCode': sku['skuCode'],
          'name': sku['name'],
          'size': sku['size'],
          'color': sku['color'],
          'qty': qty,
          'unitPriceCents': unitPrice,
          'lineTotalCents': unitPrice * qty,
        });
        stockDelta[skuId] = (stockDelta[skuId] ?? 0) - qty;
      }
      for (final entry in stockDelta.entries) {
        if (entry.value == 0) continue;
        final sku = _find('retail_skus', entry.key);
        if (sku == null) _fail('SKU record not found for stock update.');
        final nextQty = (sku['stockQty'] as int? ?? 0) + entry.value;
        if (nextQty < 0) {
          _fail(
            'Only ${sku['stockQty'] ?? 0} in stock for ${sku['name']} (${sku['size']}).',
          );
        }
        _save('retail_skus', {...sku, 'stockQty': nextQty, 'updatedAt': now});
      }
      _save('retail_sales', {
        ...sale,
        'returnedCents':
            (sale['returnedCents'] as int? ?? 0) + returnedTotalCents,
        'returnedQtyBySku': returnedQtyBySku,
        'status': allReturned ? 'returned' : 'partially_returned',
      });
      return _save(entity, {
        'id': requestId,
        'saleId': sale['id'],
        'receiptNumber': sale['receiptNumber'],
        'kind': kind,
        'returnedItems': returnedDetails,
        'replacementItems': replacementDetails,
        'returnedTotalCents': returnedTotalCents,
        'replacementTotalCents': replacementTotalCents,
        'netDeltaCents': replacementTotalCents - returnedTotalCents,
        'paymentMethod': body['paymentMethod'] ?? 'cash',
        'reason': reason,
        'currency': sale['currency'],
        'seller': sale['seller'],
        'createdAt': now,
      });
    }
    if (!repo.canManageStock) {
      _fail('Only owners and managers can change these records.');
    }
    if (entity == 'retail_skus' && method == 'PUT' && parts.length == 2) {
      final skuCode = (body['skuCode'] as String? ?? '').trim().toUpperCase();
      final name = (body['name'] as String? ?? '').trim();
      final category = (body['category'] as String? ?? 'Ready-to-Wear').trim();
      final size = (body['size'] as String? ?? 'Free Size').trim();
      final color = (body['color'] as String? ?? 'Assorted').trim();
      if (skuCode.isEmpty || name.isEmpty || size.isEmpty || color.isEmpty) {
        _fail('Enter SKU code, product name, size, and color.');
      }
      final costCents = _money(body['costCents'] ?? 0);
      final priceCents = _money(body['priceCents']);
      if (priceCents <= 0) _fail('Selling price must be greater than zero.');
      final minStockQty = body['minStockQty'] as int? ?? 0;
      if (minStockQty < 0) _fail('Low-stock threshold cannot be negative.');
      final archived = body['archived'] == true;
      final conflict = records('retail_skus').any(
        (s) =>
            s['id'] != parts[1] &&
            s['skuCode'] == skuCode &&
            s['archived'] != true,
      );
      if (conflict && !archived) {
        _fail(
          'SKU code $skuCode is already assigned to another active product.',
        );
      }
      final old = _find(entity, parts[1]);
      final stockQty = old != null
          ? (old['stockQty'] as int? ?? 0)
          : (body['stockQty'] as int? ?? 0);
      if (stockQty < 0) _fail('Stock quantity cannot be negative.');
      if (archived && old != null && stockQty > 0) {
        _fail(
          'Clear or adjust remaining stock to zero before archiving this SKU.',
        );
      }
      return _save(entity, {
        'id': parts[1],
        'skuCode': skuCode,
        'name': name,
        'category': category,
        'size': size,
        'color': color,
        'brand': (body['brand'] as String? ?? '').trim(),
        'costCents': costCents,
        'priceCents': priceCents,
        'minStockQty': minStockQty,
        'stockQty': stockQty,
        'currency': old?['currency'] ?? repo.currency,
        'archived': archived,
        'createdAt': old?['createdAt'] ?? now,
        'updatedAt': now,
      });
    }
    if (entity == 'retail_skus' &&
        method == 'POST' &&
        parts.length == 3 &&
        parts[2] == 'adjust') {
      final sku = _find(entity, parts[1]);
      if (sku == null) _fail('Retail SKU not found.');
      if (sku['archived'] == true) {
        _fail('Restore this SKU before adjusting stock.');
      }
      final reqId = (body['requestId'] as String? ?? '').trim();
      final adjKey = 'retail_sku_adjustments';
      final previous = _find(adjKey, reqId);
      if (previous != null) return sku;
      final delta = body['delta'] as int? ?? 0;
      if (delta == 0) _fail('Stock adjustment cannot be zero.');
      final reason = (body['reason'] as String? ?? '').trim();
      if (reason.isEmpty) _fail('Enter an adjustment reason.');
      final nextQty = (sku['stockQty'] as int? ?? 0) + delta;
      if (nextQty < 0) {
        _fail('Insufficient stock on hand for this adjustment.');
      }
      _save(adjKey, {'id': reqId, 'skuId': parts[1], 'delta': delta});
      return _save(entity, {...sku, 'stockQty': nextQty, 'updatedAt': now});
    }
    if (entity == 'finance-settings') {
      if (repo.memberRole != 'owner') {
        _fail('Only the owner can change finance settings.');
      }
      if (!countryChoices.containsKey(body['country']) ||
          !currencyChoices.containsKey(body['currency'])) {
        _fail('Choose a supported country and currency.');
      }
      final rate = body['taxBps'];
      if (rate is! int || rate < 0 || rate > 10000) {
        _fail('Enter a valid tax rate.');
      }
      settings = Map.of(body);
      return settings!;
    }
    if (entity == 'employees' && method == 'PUT') {
      if ((body['name'] as String? ?? '').trim().isEmpty) {
        _fail('Enter an employee name.');
      }
      if (validDate(body['startDate'] ?? '') != null) {
        _fail('Enter a valid start date.');
      }
      _money(body['rateCents']);
      final old = _find(entity, parts[1]);
      return _save(entity, {
        ...body,
        'id': parts[1],
        'currency': old?['currency'] ?? repo.currency,
      });
    }
    if (entity == 'attendance') {
      final employee = _find('employees', body['employeeId']);
      if (employee == null || employee['archived'] == true) {
        _fail('Choose an active employee.');
      }
      if (validDate(body['date'] ?? '') != null ||
          (body['date'] as String).compareTo(dateOnly(DateTime.now())) > 0 ||
          (body['date'] as String).compareTo(employee['startDate']) < 0) {
        _fail('Choose a valid attendance date.');
      }
      if (!['present', 'halfDay', 'absent', 'leave'].contains(body['status'])) {
        _fail('Choose an attendance status.');
      }
      if (records('payroll').any(
        (p) =>
            p['employeeId'] == employee['id'] &&
            p['month'] == body['date'].substring(0, 7) &&
            p['status'] != 'void',
      )) {
        _fail('Attendance is locked by issued payroll.');
      }
      return _save(entity, {
        ...body,
        'id': '${body['employeeId']}_${body['date']}',
      });
    }
    if (entity == 'payroll' && method == 'POST') {
      final old = _find(entity, body['requestId']);
      if (old != null) return old;
      final employee = _find('employees', body['employeeId']);
      if (employee == null) _fail('Choose an employee.');
      final month = body['month'] as String;
      if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month) ||
          month.compareTo(dateOnly(DateTime.now()).substring(0, 7)) >= 0) {
        _fail('Choose a completed payroll month.');
      }
      if (records(entity).any(
        (p) =>
            p['employeeId'] == employee['id'] &&
            p['month'] == month &&
            p['status'] != 'void',
      )) {
        _fail('Payroll was already issued for this month.');
      }
      final attendance = records('attendance')
          .where(
            (a) =>
                a['employeeId'] == employee['id'] &&
                (a['date'] as String).startsWith(month),
          )
          .toList();
      final days = body['workingDays'];
      if (days is! int || days < 1 || days > 31 || days != attendance.length) {
        _fail('Record attendance for all working days before issuing payroll.');
      }
      final units = attendance.fold<int>(
        0,
        (n, a) =>
            n +
            (a['status'] == 'present' ||
                    (a['status'] == 'leave' && a['paid'] == true)
                ? 2
                : a['status'] == 'halfDay'
                ? 1
                : 0),
      );
      final base =
          ((employee['rateCents'] as int) *
                  units /
                  (employee['payBasis'] == 'daily' ? 2 : days * 2))
              .round();
      final additions = _money(body['additionsCents'] ?? 0),
          deductions = _money(body['deductionsCents'] ?? 0);
      if (deductions > base + additions) _fail('Deductions exceed earnings.');
      final record = {
        ...body,
        'id': body['requestId'],
        'seller': repo.businessProfile.toJson(),
        'employeeName': employee['name'],
        'currency': employee['currency'],
        'rateCents': employee['rateCents'],
        'payBasis': employee['payBasis'],
        'baseCents': base,
        'netCents': base + additions - deductions,
        'paidHalfDays': units,
        'status': 'issued',
        'issuedAt': now,
      };
      if (parts.length > 1 && parts[1] == 'preview') return record;
      return _save(entity, record);
    }
    if (entity == 'expenses' && method == 'POST') {
      final old = _find(entity, body['requestId']);
      if (old != null) return old;
      if (_money(body['amountCents']) == 0 ||
          validDate(body['date'] ?? '') != null ||
          (body['date'] as String).compareTo(dateOnly(DateTime.now())) > 0 ||
          (body['description'] as String? ?? '').isEmpty) {
        _fail('Enter a valid incurred expense.');
      }
      return _save(entity, {
        ...body,
        'id': body['requestId'],
        'currency': repo.currency,
        'status': 'recorded',
        'createdAt': now,
      });
    }
    if (entity == 'invoices' && method == 'POST') {
      final order = repo.order(body['orderId']);
      if (order == null || order.stage == OrderStage.cancelled) {
        _fail('Choose an active order.');
      }
      final old = _find(entity, order.id);
      if (old != null) return old;
      final profile = repo.businessProfile;
      if (profile.legalName.isEmpty || profile.address.isEmpty) {
        _fail('Set your legal business name and address first.');
      }
      final rate = settings?['taxMode'] == 'inclusive'
          ? settings!['taxBps'] as int
          : 0;
      final subtotal = inclusiveTaxParts(order.priceCents, rate).subtotalCents;
      final customer = repo.customer(order.customerId)!;
      return _save(entity, {
        'id': order.id,
        'billingAddress': body['billingAddress'],
        'buyerTaxId': body['buyerTaxId'] ?? '',
        'itemTaxCode': body['itemTaxCode'] ?? '',
        'orderId': order.id,
        'number':
            '${settings?['invoicePrefix'] ?? 'INV'}-${(_invoiceNumber++).toString().padLeft(5, '0')}',
        'itemName': order.itemName,
        'currency': order.currency,
        'seller': profile.toJson(),
        'customer': customer.toJson(),
        'country': settings?['country'] ?? 'US',
        'taxMode': settings?['taxMode'] ?? 'none',
        'taxLabel': settings?['taxLabel'] ?? 'Tax',
        'taxBps': rate,
        'subtotalCents': subtotal,
        'taxCents': order.priceCents - subtotal,
        'totalCents': order.priceCents,
        'creditedCents': 0,
        'refundedCents': 0,
        'paidAtIssueCents': order.paidCents,
        'issuedAt': now,
        'status': 'issued',
      });
    }
    if (entity == 'credits') {
      final old = _find(entity, body['requestId']);
      if (old != null) return old;
      final invoice = _find('invoices', body['invoiceId']);
      if (invoice == null) _fail('Invoice not found.');
      final order = repo.order(invoice['orderId'])!;
      final amount = _money(body['amountCents']),
          refund = _money(body['refundCents'] ?? 0);
      final credited = (invoice['creditedCents'] as int) + amount,
          refunded = (invoice['refundedCents'] as int) + refund;
      if (amount == 0 ||
          refund > amount ||
          credited > order.priceCents ||
          refunded > order.paidCents ||
          order.paidCents - refunded > order.priceCents - credited ||
          (refund > 0 && (body['reference'] as String? ?? '').isEmpty) ||
          (body['reason'] as String? ?? '').isEmpty) {
        _fail(
          'Check the credit, refund and reference against this invoice’s balance.',
        );
      }
      _save('invoices', {
        ...invoice,
        'creditedCents': credited,
        'refundedCents': refunded,
      });
      repo.applyOrderAdjustment(order.id, credited, refunded);
      return _save(entity, {
        ...body,
        'id': body['requestId'],
        'currency': order.currency,
        'invoiceNumber': invoice['number'],
        'seller': invoice['seller'],
        'taxCents':
            inclusiveTaxParts(
              order.priceCents - (invoice['creditedCents'] as int),
              invoice['taxBps'],
            ).taxCents -
            inclusiveTaxParts(
              order.priceCents - credited,
              invoice['taxBps'],
            ).taxCents,
        'createdAt': now,
      });
    }
    if (method == 'PATCH' && ['payroll', 'expenses'].contains(entity)) {
      final old = _find(entity, parts[1]);
      if (old == null) _fail('Record not found.');
      if (body['action'] == 'void') {
        if (old['status'] == 'paid' ||
            (body['reason'] as String? ?? '').trim().isEmpty) {
          _fail('Enter a reason. Paid payroll cannot be voided.');
        }
        return _save(entity, {
          ...old,
          'status': 'void',
          'voidReason': body['reason'],
        });
      }
      if (entity == 'payroll' &&
          body['action'] == 'paid' &&
          old['status'] == 'issued' &&
          (body['reference'] as String? ?? '').trim().isNotEmpty) {
        return _save(entity, {
          ...old,
          'status': 'paid',
          'paymentReference': body['reference'],
        });
      }
    }
    _fail('This action is unavailable.');
  }
}
