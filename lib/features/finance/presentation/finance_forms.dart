import 'package:flutter/material.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/finance_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/operation_form.dart';

String? validAmount(String value) => parseMoney(value) == null
    ? 'Use a non-negative amount with up to two decimals.'
    : null;
String? positiveAmount(String value) =>
    parseMoney(value) == null || parseMoney(value) == 0
    ? 'Enter an amount greater than zero.'
    : null;
String? workingDays(String value) =>
    int.tryParse(value) == null || int.parse(value) < 1 || int.parse(value) > 31
    ? 'Enter 1 to 31 working days.'
    : null;
Future<void> employeeForm(
  BuildContext context,
  BusinessRepository repo, [
  Map<String, dynamic>? old,
]) async {
  final id = old?['id'] as String? ?? newRequestId();
  await showOperationForm(
    context,
    title: old == null ? 'New employee' : 'Edit employee',
    help:
        'Employee records do not grant sign-in access. Payroll uses this pay rate when you issue it; review it before issuing a historical period.',
    fields: [
      OperationField(
        'name',
        'Employee name',
        required: true,
        value: old?['name'] ?? '',
      ),
      OperationField(
        'role',
        'Job title',
        value: old?['role'] ?? '',
        maxLength: 100,
      ),
      OperationField(
        'phone',
        'Phone',
        value: old?['phone'] ?? '',
        maxLength: 40,
      ),
      OperationField(
        'startDate',
        'Start date',
        value: old?['startDate'] ?? dateOnly(DateTime.now()),
        date: true,
        validate: validDate,
      ),
      OperationField(
        'payBasis',
        'Pay basis',
        value: old?['payBasis'] ?? 'daily',
        choices: const {
          'daily': 'Per working day',
          'monthly': 'Per month · prorated by attendance',
        },
      ),
      OperationField(
        'rate',
        context.tr('Pay rate ({currency})', {
          'currency': old?['currency'] ?? repo.currency,
        }),
        value: ((old?['rateCents'] ?? 0) / 100).toStringAsFixed(2),
        validate: validAmount,
      ),
      if (old != null)
        OperationField(
          'archived',
          'Status',
          value: '${old['archived'] == true}',
          choices: const {'false': 'Active', 'true': 'Archived'},
        ),
    ],
    save: (v) async {
      await repo.businessAction('PUT', 'employees/$id', {
        ...v,
        'rateCents': parseMoney(v['rate']!)!,
        'archived': v['archived'] == 'true',
      });
    },
  );
}

Future<void> attendanceForm(
  BuildContext context,
  BusinessRepository repo,
) async {
  final employees = repo
      .records('employees')
      .where((e) => e['archived'] != true)
      .toList();
  if (employees.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Add an active employee first.'))),
    );
    return;
  }
  await showOperationForm(
    context,
    title: 'Record attendance',
    help:
        'Use one entry for each scheduled working day, including absences and leave. Issued payroll locks that month’s attendance.',
    fields: [
      OperationField(
        'employeeId',
        'Employee',
        value: employees.first['id'],
        required: true,
        choices: {for (final e in employees) e['id']: e['name']},
      ),
      OperationField(
        'date',
        'Date',
        value: dateOnly(DateTime.now()),
        date: true,
        validate: validDate,
      ),
      const OperationField(
        'status',
        'Attendance',
        value: 'present',
        choices: {
          'present': 'Present · full day',
          'halfDay': 'Half day',
          'absent': 'Absent',
          'leave': 'Leave',
        },
      ),
      const OperationField(
        'paid',
        'If leave',
        value: 'false',
        choices: {'false': 'Unpaid leave', 'true': 'Paid leave'},
      ),
      const OperationField('note', 'Note', maxLength: 500),
    ],
    save: (v) async {
      await repo.businessAction('PUT', 'attendance', {
        ...v,
        'paid': v['paid'] == 'true',
      });
    },
  );
}

Future<void> payrollForm(BuildContext context, BusinessRepository repo) async {
  final employees = repo.records('employees');
  if (employees.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Add an employee and attendance first.')),
      ),
    );
    return;
  }
  final now = DateTime.now(), requestId = newRequestId();
  final months = {
    for (var i = 1; i <= 60; i++)
      dateOnly(DateTime(now.year, now.month - i, 1)).substring(0, 7): dateOnly(
        DateTime(now.year, now.month - i, 1),
      ).substring(0, 7),
  };
  await showOperationForm(
    context,
    title: 'Prepare payroll',
    button: 'Preview payroll',
    help:
        'Only completed months can be issued. Enter the number of scheduled working days, then record every one as present, absent or leave. Add approved overtime/bonuses and deductions manually. No statutory deductions or bank transfers happen automatically.',
    fields: [
      OperationField(
        'employeeId',
        'Employee',
        value: employees.first['id'],
        required: true,
        choices: {
          for (final e in employees) e['id']: '${e['name']} · ${e['currency']}',
        },
      ),
      OperationField(
        'month',
        'Payroll month',
        value: months.keys.first,
        choices: months,
      ),
      const OperationField(
        'workingDays',
        'Scheduled working days',
        value: '26',
        validate: workingDays,
      ),
      const OperationField(
        'additions',
        'Approved additions / overtime',
        value: '0',
        validate: validAmount,
      ),
      const OperationField(
        'deductions',
        'Approved deductions',
        value: '0',
        validate: validAmount,
      ),
      const OperationField(
        'note',
        'Calculation notes',
        multiline: true,
        maxLength: 1000,
      ),
    ],
    save: (v) async {
      final body = <String, dynamic>{
        ...v,
        'requestId': requestId,
        'workingDays': int.parse(v['workingDays']!),
        'additionsCents': parseMoney(v['additions']!)!,
        'deductionsCents': parseMoney(v['deductions']!)!,
      };
      final preview = await repo.businessAction(
        'POST',
        'payroll/preview',
        body,
      );
      if (!context.mounted) return;
      final c = preview['currency'] as String;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.tr('Review payroll')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${preview['employeeName']} · ${preview['month']}'),
                Text(
                  ctx.tr('Paid days: {days}', {
                    'days': '${(preview['paidHalfDays'] as int) / 2}',
                  }),
                ),
                Text(
                  ctx.tr('Base earnings: {amount}', {
                    'amount': formatMoney(preview['baseCents'], currency: c),
                  }),
                ),
                Text(
                  ctx.tr('Additions: {amount}', {
                    'amount': formatMoney(
                      preview['additionsCents'],
                      currency: c,
                    ),
                  }),
                ),
                Text(
                  ctx.tr('Deductions: {amount}', {
                    'amount': formatMoney(
                      preview['deductionsCents'],
                      currency: c,
                    ),
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.tr('Net pay: {amount}', {
                    'amount': formatMoney(preview['netCents'], currency: c),
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.tr(
                    'Issuing freezes this calculation and locks attendance. Payment is recorded separately after you pay the employee.',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Revise')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('Issue payroll')),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        throw const BusinessException(
          'Payroll was not issued. Revise the entries if needed.',
        );
      }
      await repo.businessAction('POST', 'payroll', {
        ...body,
        'expectedNetCents': preview['netCents'],
        'expectedBaseCents': preview['baseCents'],
        'expectedRateCents': preview['rateCents'],
      });
    },
  );
}

Future<void> expenseForm(BuildContext context, BusinessRepository repo) async {
  final requestId = newRequestId();
  await showOperationForm(
    context,
    title: 'Record expense',
    help: context.tr(
      'Record a business expense already incurred, in {currency}. This does not send a payment.',
      {'currency': repo.currency},
    ),
    fields: [
      OperationField(
        'date',
        'Expense date',
        value: dateOnly(DateTime.now()),
        date: true,
        validate: validDate,
      ),
      const OperationField(
        'category',
        'Category',
        value: 'Materials',
        choices: {
          'Materials': 'Materials',
          'Rent': 'Rent',
          'Utilities': 'Utilities',
          'Transport': 'Transport',
          'Marketing': 'Marketing',
          'Other': 'Other',
        },
      ),
      const OperationField('vendor', 'Vendor', maxLength: 160),
      const OperationField(
        'description',
        'Description',
        required: true,
        multiline: true,
        maxLength: 1000,
      ),
      OperationField(
        'amount',
        context.tr('Amount ({currency})', {'currency': repo.currency}),
        validate: positiveAmount,
      ),
      const OperationField(
        'reference',
        'Receipt / payment reference',
        maxLength: 120,
      ),
    ],
    save: (v) async {
      await repo.businessAction('POST', 'expenses', {
        ...v,
        'requestId': requestId,
        'amountCents': parseMoney(v['amount']!)!,
      });
    },
  );
}

Future<void> voidFinanceRecord(
  BuildContext context,
  BusinessRepository repo,
  String collection,
  String id,
) async => showOperationForm(
  context,
  title: 'Void this record',
  button: 'Confirm void',
  help:
      'The original record and reason will stay in the audit trail. A voided expense is excluded from reports. Voiding unpaid payroll unlocks its attendance for correction.',
  fields: const [
    OperationField(
      'reason',
      'Reason',
      required: true,
      multiline: true,
      maxLength: 1000,
    ),
  ],
  save: (v) async {
    await repo.businessAction('PATCH', '$collection/$id', {
      'action': 'void',
      ...v,
    });
  },
);
Future<void> markPayrollPaid(
  BuildContext context,
  BusinessRepository repo,
  String id,
) async => showOperationForm(
  context,
  title: 'Record payroll payment',
  help:
      'Only continue after you have paid this employee outside CRAMA. This records the payment; it does not transfer funds.',
  fields: const [
    OperationField('reference', 'Payment reference', required: true),
  ],
  save: (v) async {
    await repo.businessAction('PATCH', 'payroll/$id', {'action': 'paid', ...v});
  },
);
