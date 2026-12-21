import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/data/operations_models.dart';
import 'package:crama/core/data/finance_models.dart';
import 'package:crama/core/theme/crama_theme.dart';
import 'package:crama/features/staff/presentation/staff_screen.dart';
import 'package:crama/features/finance/presentation/expenses_screen.dart';
import 'package:crama/features/finance/presentation/finance_settings_screen.dart';
import 'package:crama/features/finance/presentation/financial_document.dart';
import 'package:crama/features/finance/presentation/integration_screens.dart';
import 'package:crama/features/billing/presentation/finalize_billing_screen.dart';

Map<String, dynamic> settings(String currency) => {
  'country': 'IN',
  'currency': currency,
  'timeZone': 'Asia/Kolkata',
  'taxMode': 'inclusive',
  'taxBps': 1800,
  'taxLabel': 'Configured tax',
  'invoicePrefix': 'CRM',
};
Future<void> mount(WidgetTester tester, BusinessRepository repo, Widget page) =>
    tester.pumpWidget(
      MaterialApp(
        theme: CramaTheme.editorialTheme,
        home: StudioScope(repository: repo, child: page),
      ),
    );
Future<void> tap(WidgetTester tester, String text, {Type? type}) async {
  final finder = type == null
      ? find.text(text)
      : find.widgetWithText(type, text);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String field, String text) async {
  final f = find.byKey(Key('operation-$field'));
  await tester.ensureVisible(f);
  await tester.enterText(f, text);
}

void main() {
  test(
    'currency is retained in financial models and inclusive tax is exact',
    () {
      final order = StudioOrder(
        id: 'ORD-1',
        currency: 'INR',
        customerId: 'c',
        garmentId: 'g',
        itemName: 'Item',
        createdAt: DateTime(2026),
        dueDate: DateTime(2027),
        priceCents: 11800,
        paidCents: 10000,
        creditedCents: 1180,
        refundedCents: 1000,
      );
      final copy = StudioOrder.fromJson(
        order.toJson(),
      ).copyWith(stage: OrderStage.ready);
      expect(copy.currency, 'INR');
      expect(copy.totalCents, 10620);
      expect(copy.netPaidCents, 9000);
      expect(copy.balanceCents, 1620);
      expect(inclusiveTaxParts(11800, 1800), (
        subtotalCents: 10000,
        taxCents: 1800,
      ));
      expect(inclusiveTaxParts(1, 10000), (subtotalCents: 1, taxCents: 0));
      expect(formatMoney(12345, currency: 'INR'), 'INR 123.45');
    },
  );
  for (final width in [360.0, 1200.0]) {
    testWidgets(
      'country selection, employee, attendance, reviewed payroll, expense and invoice at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = DemoBusinessRepository(seed: false);
        await repo.saveProfile(
          const BusinessProfile(
            legalName: 'Test Atelier',
            address: 'Business address',
          ),
        );
        final customer = await repo.createCustomer(
          name: 'Test client',
          phone: '',
          email: '',
        );
        final commission = await repo.createOrder(
          OrderDraft(
            id: 'finance-order',
            updatedAt: DateTime.now(),
            customerId: customer.id,
            garmentId: 'leather-holdall',
            priceCents: 11800,
            depositCents: 2000,
            dueDate: DateTime.now().add(const Duration(days: 7)),
          ),
        );
        await mount(tester, repo, const FinanceSettingsScreen());
        await tester.pumpAndSettle();
        await tap(tester, 'Edit finance settings');
        final country = find.byKey(const Key('operation-country'));
        await tester.ensureVisible(country);
        await tester.tap(country);
        await tester.pumpAndSettle();
        await tester.tap(find.text('India').last);
        await tester.pumpAndSettle();
        final currency = find.byKey(const Key('operation-currency'));
        await tester.ensureVisible(currency);
        await tester.tap(currency);
        await tester.pumpAndSettle();
        await tester.tap(find.text('INR · Indian rupee').last);
        await tester.pumpAndSettle();
        await tap(tester, 'Save', type: FilledButton);
        expect(repo.currency, 'INR');
        expect(repo.order(commission.id)!.currency, 'USD');
        await mount(tester, repo, const StaffScreen());
        await tester.pumpAndSettle();
        await tap(tester, 'New employee');
        await enter(tester, 'name', 'Test tailor');
        await enter(tester, 'startDate', '2000-01-01');
        await enter(tester, 'rate', '100');
        await tap(tester, 'Save', type: FilledButton);
        expect(repo.records('employees').single['currency'], 'INR');
        await tap(tester, 'Attendance');
        await tap(tester, 'Record attendance');
        final month = dateOnly(
          DateTime(DateTime.now().year, DateTime.now().month - 1, 1),
        ).substring(0, 7);
        await enter(tester, 'date', '$month-01');
        await tap(tester, 'Save', type: FilledButton);
        expect(repo.records('attendance').single['status'], 'present');
        await tap(tester, 'Payroll');
        await tap(tester, 'Prepare payroll');
        await enter(tester, 'workingDays', '1');
        await tap(tester, 'Preview payroll', type: FilledButton);
        expect(find.text('Review payroll'), findsOneWidget);
        expect(repo.records('payroll'), isEmpty);
        await tap(tester, 'Issue payroll', type: FilledButton);
        expect(repo.records('payroll').single['netCents'], 10000);
        await tap(tester, 'Record payment');
        await enter(tester, 'reference', 'Paid outside app');
        await tap(tester, 'Save', type: FilledButton);
        expect(repo.records('payroll').single['status'], 'paid');
        await mount(tester, repo, const ExpensesScreen());
        await tester.pumpAndSettle();
        await tap(tester, 'Record expense');
        await enter(tester, 'description', 'Thread purchase');
        await enter(tester, 'amount', '12.50');
        await tap(tester, 'Save', type: FilledButton);
        expect(repo.records('expenses').single['amountCents'], 1250);
        await tap(tester, 'Void with reason');
        await enter(tester, 'reason', 'Duplicate receipt');
        await tap(tester, 'Confirm void', type: FilledButton);
        expect(repo.records('expenses').single['status'], 'void');
        await mount(tester, repo, const FinalizeBillingScreen());
        await tester.pumpAndSettle();
        await tap(tester, 'Issue invoice');
        await enter(tester, 'billingAddress', 'Customer address');
        await tap(tester, 'Issue invoice', type: FilledButton);
        expect(repo.records('invoices').single['currency'], 'USD');
        expect(repo.records('invoices').single['totalCents'], 11800);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        repo.dispose();
      },
    );
  }
  testWidgets('AI retries reuse the same request after an uncertain response', (
    tester,
  ) async {
    final repo = _RetryAIRepository();
    await mount(tester, repo, const AIConsoleScreen());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'What next?');
    await tester.pump();
    await tap(tester, 'Ask Copilot', type: FilledButton);
    expect(
      find.text('The first response could not be confirmed.'),
      findsOneWidget,
    );
    await tap(tester, 'Ask Copilot', type: FilledButton);
    expect(repo.ids.length, 2);
    expect(repo.ids[0], repo.ids[1]);
    expect(find.text('Review your active orders.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
  testWidgets(
    'invoice, credit and payslip PDF exports are generated from saved snapshots',
    (tester) async {
      final invoice = <String, dynamic>{
        'id': 'order-1',
        'number': 'CRM-00001',
        'orderId': 'ORD-00001',
        'seller': {
          'legalName': 'Sample Atelier Pvt Ltd',
          'address': '12 Sample Lane\nSample City',
          'email': 'studio@example.test',
          'taxId': 'SAMPLE-TAX-ID',
        },
        'customer': {'name': 'Sample Customer'},
        'billingAddress': '34 Customer Road\nCustomer City',
        'buyerTaxId': '',
        'itemTaxCode': '',
        'currency': 'INR',
        'issuedAt': '2026-12-06T10:00:00.000Z',
        'itemName': 'Bespoke formal garment',
        'taxLabel': 'Configured tax',
        'taxBps': 1800,
        'subtotalCents': 10000,
        'taxCents': 1800,
        'totalCents': 11800,
        'paidAtIssueCents': 2000,
        'creditedCents': 0,
        'refundedCents': 0,
      };
      final payslip = <String, dynamic>{
        'id': 'payslip-1',
        'seller': invoice['seller'],
        'employeeName': 'Sample Tailor',
        'month': '2026-11',
        'status': 'issued',
        'payBasis': 'monthly',
        'rateCents': 300000,
        'workingDays': 26,
        'paidHalfDays': 50,
        'baseCents': 288462,
        'additionsCents': 10000,
        'deductionsCents': 5000,
        'netCents': 293462,
        'currency': 'INR',
        'note': 'Approved attendance and adjustments.',
      };
      final credit = <String, dynamic>{
        'id': 'credit-1',
        'seller': invoice['seller'],
        'invoiceNumber': invoice['number'],
        'createdAt': '2026-12-06T11:00:00.000Z',
        'amountCents': 1180,
        'taxCents': 180,
        'refundCents': 0,
        'reference': '',
        'reason': 'Agreed alteration allowance',
        'currency': 'INR',
      };
      await tester.runAsync(() async {
        for (final item in {
          'invoice': invoice,
          'payslip': payslip,
          'credit': credit,
        }.entries) {
          final bytes = await buildFinancialPdf(item.key, item.value);
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          expect(bytes.length, greaterThan(1000));
          if (const bool.fromEnvironment('CRAMA_CAPTURE_DOCUMENTS')) {
            final file = File('build/finance-documents/${item.key}.pdf');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes);
          }
        }
      });
    },
  );
}

class _RetryAIRepository extends DemoBusinessRepository {
  final ids = <String>[];
  @override
  Future<Map<String, dynamic>> businessAction(
    String method,
    String path, [
    Map<String, dynamic> body = const {},
  ]) async {
    if (method == 'GET') {
      return {
        'aiConfigured': true,
        'aiProvider': 'Mock provider',
        'aiDailyLimit': 5,
      };
    }
    ids.add(body['requestId']);
    if (ids.length == 1) {
      throw const BusinessException(
        'The first response could not be confirmed.',
      );
    }
    return {'answer': 'Review your active orders.'};
  }
}
