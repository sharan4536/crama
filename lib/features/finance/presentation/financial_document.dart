import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/data/business_models.dart';

Future<Uint8List> buildFinancialPdf(
  String kind,
  Map<String, dynamic> record,
) async {
  final document = pw.Document();
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/DMSans.ttf'));
  final heading = pw.Font.ttf(
    await rootBundle.load('assets/fonts/CormorantGaramond.ttf'),
  );
  final currency = record['currency'] as String? ?? 'USD';
  String money(dynamic n) =>
      formatMoney((n as num?)?.toInt() ?? 0, currency: currency);
  final seller = Map<String, dynamic>.from(record['seller'] as Map? ?? {});
  pw.Widget line(String label, String value, {bool strong = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 5),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: pw.Text(label)),
            pw.SizedBox(width: 16),
            pw.Expanded(
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
                style: strong
                    ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
                    : null,
              ),
            ),
          ],
        ),
      );
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(42),
      theme: pw.ThemeData.withFont(base: font, bold: font),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 18),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'CRAMA · Business records',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.Text(
          kind == 'invoice'
              ? 'Invoice'
              : kind == 'credit'
              ? 'Credit note'
              : kind == 'receipt'
              ? 'Sales receipt'
              : 'Payslip',
          style: pw.TextStyle(
            font: heading,
            fontSize: 34,
            color: PdfColor.fromHex('#694955'),
          ),
        ),
        pw.SizedBox(height: 12),
        if (seller['legalName'] != null)
          pw.Text(
            seller['legalName'],
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
        if (seller['address'] != null) pw.Text(seller['address']),
        if ((seller['email'] ?? '').toString().isNotEmpty)
          pw.Text(seller['email']),
        if ((seller['phone'] ?? '').toString().isNotEmpty)
          pw.Text(seller['phone']),
        if ((seller['taxId'] ?? '').toString().isNotEmpty)
          pw.Text('Tax identifier: ${seller['taxId']}'),
        pw.SizedBox(height: 24),
        if (kind == 'invoice') ...[
          line('Invoice number', '${record['number']}'),
          line('Issued', '${record['issuedAt']}'.split('T').first),
          line('Order', '${record['orderId']}'),
          line('Currency', currency),
          pw.Divider(),
          pw.Text(
            'Bill to',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text('${record['customer']['name']}'),
          if (record['billingAddress'] != null)
            pw.Text(record['billingAddress']),
          if ((record['buyerTaxId'] ?? '').toString().isNotEmpty)
            pw.Text('Tax identifier: ${record['buyerTaxId']}'),
          pw.SizedBox(height: 24),
          pw.TableHelper.fromTextArray(
            headers: ['Description', 'Amount ($currency)'],
            data: [
              [
                record['itemName'],
                ((record['subtotalCents'] as int) / 100).toStringAsFixed(2),
              ],
            ],
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F2EBED'),
            ),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellPadding: const pw.EdgeInsets.all(10),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
            },
          ),
          if ((record['itemTaxCode'] ?? '').toString().isNotEmpty)
            line('Item / service tax code', record['itemTaxCode']),
          pw.SizedBox(height: 16),
          line('Subtotal', money(record['subtotalCents'])),
          line(
            '${record['taxLabel'] ?? 'Tax'} (${(record['taxBps'] as int) / 100}%, included)',
            money(record['taxCents']),
          ),
          line('Invoice total', money(record['totalCents']), strong: true),
          line('Received at issue', money(record['paidAtIssueCents'])),
          if ((record['creditedCents'] ?? 0) > 0)
            line('Credits recorded', money(record['creditedCents'])),
          if ((record['refundedCents'] ?? 0) > 0)
            line('Refunds recorded', money(record['refundedCents'])),
          pw.SizedBox(height: 18),
          pw.Text(
            'The quoted total includes the tax shown above. Later receipts, credits and refunds are recorded separately in CRAMA.',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ] else if (kind == 'credit') ...[
          line('Invoice', '${record['invoiceNumber']}'),
          line('Issued', '${record['createdAt']}'.split('T').first),
          line('Credit', money(record['amountCents']), strong: true),
          line('Included tax reversal', money(record['taxCents'])),
          line('Refund already recorded', money(record['refundCents'])),
          line('Refund reference', '${record['reference'] ?? ''}'),
          pw.SizedBox(height: 16),
          pw.Text('Reason: ${record['reason']}'),
        ] else if (kind == 'receipt') ...[
          line('Receipt number', '${record['receiptNumber'] ?? record['id']}'),
          line('Date', '${record['createdAt']}'.split('T').first),
          line('Customer', '${record['customerName'] ?? 'Walk-in customer'}'),
          line(
            'Payment method',
            '${record['paymentMethod'] ?? 'cash'}'.toUpperCase(),
          ),
          line('Status', '${record['status'] ?? 'completed'}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Item', 'Variant', 'Qty', 'Total ($currency)'],
            data: [
              for (final item in (record['items'] as List? ?? []))
                [
                  '${item['name']} (${item['skuCode']})',
                  '${item['size']} · ${item['color']}',
                  '${item['qty']}',
                  (((item['lineTotalCents'] as num?)?.toInt() ?? 0) / 100)
                      .toStringAsFixed(2),
                ],
            ],
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F2EBED'),
            ),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellPadding: const pw.EdgeInsets.all(8),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
            },
          ),
          pw.SizedBox(height: 16),
          if ((record['discountCents'] as num? ?? 0) > 0)
            line('Discount', '-${money(record['discountCents'])}'),
          line('Subtotal', money(record['subtotalCents'])),
          line(
            '${record['taxLabel'] ?? 'Tax'} (${((record['taxBps'] as num?)?.toInt() ?? 0) / 100}%, included)',
            money(record['taxCents']),
          ),
          line('Total paid', money(record['totalCents']), strong: true),
          if ((record['returnedCents'] as num? ?? 0) > 0)
            line('Returned / exchanged', money(record['returnedCents'])),
        ] else ...[
          line('Employee', '${record['employeeName']}'),
          line('Period', '${record['month']}'),
          line('Status', '${record['status']}'),
          line('Pay basis', '${record['payBasis']}'),
          line('Rate', money(record['rateCents'])),
          line('Scheduled days', '${record['workingDays']}'),
          line('Paid days', '${(record['paidHalfDays'] as int) / 2}'),
          pw.Divider(),
          line('Base earnings', money(record['baseCents'])),
          line('Approved additions', money(record['additionsCents'])),
          line('Approved deductions', money(record['deductionsCents'])),
          line('Net pay', money(record['netCents']), strong: true),
          if (record['paymentReference'] != null)
            line('Payment reference', record['paymentReference']),
          if ((record['note'] ?? '').toString().isNotEmpty)
            pw.Text('Calculation notes: ${record['note']}'),
          pw.SizedBox(height: 18),
          pw.Text(
            'Attendance and manually approved additions/deductions form this payroll calculation. This document does not initiate a bank transfer.',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ],
    ),
  );
  return document.save();
}

Future<void> openFinancialDocument(
  BuildContext context,
  String kind,
  Map<String, dynamic> record,
) async {
  try {
    final bytes = await buildFinancialPdf(kind, record);
    if (!context.mounted) return;
    final name =
        '$kind-${record['receiptNumber'] ?? record['number'] ?? record['month'] ?? record['id']}'
            .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(
              kind == 'invoice'
                  ? 'Invoice PDF'
                  : kind == 'credit'
                  ? 'Credit note PDF'
                  : kind == 'receipt'
                  ? 'Receipt PDF'
                  : 'Payslip PDF',
            ),
          ),
          body: PdfPreview(
            build: (_) async => bytes,
            pdfFileName: '$name.pdf',
            canChangeOrientation: false,
            canChangePageFormat: false,
            initialPageFormat: PdfPageFormat.a4,
          ),
        ),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The document could not be opened. Please try again.'),
        ),
      );
    }
  }
}
