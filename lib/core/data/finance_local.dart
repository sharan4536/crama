import 'business_repository.dart';
import 'business_models.dart';
import 'finance_models.dart';

/// Session-only demo bookkeeping. Production authorization and arithmetic live in the API.
class LocalFinanceStore {
  final _rows = <String, List<Map<String, dynamic>>>{};
  Map<String, dynamic>? settings;
  int _invoiceNumber = 1;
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
    if (!repo.canManageStock) {
      _fail('Only owners and managers can change these records.');
    }
    final now = DateTime.now().toIso8601String();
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
