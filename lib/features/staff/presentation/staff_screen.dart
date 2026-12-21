import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/finance_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../finance/presentation/finance_forms.dart';
import '../../finance/presentation/financial_document.dart';

class StaffScreen extends StatefulWidget {
  final String initialTab;
  const StaffScreen({super.key, this.initialTab = 'employees'});
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  String _tab = 'employees', _date = dateOnly(DateTime.now()), _query = '';
  int _limit = 100;
  @override
  void initState() {
    super.initState();
    _tab = ['employees', 'attendance', 'payroll'].contains(widget.initialTab)
        ? widget.initialTab
        : 'employees';
  }

  @override
  void didUpdateWidget(StaffScreen old) {
    super.didUpdateWidget(old);
    if (old.initialTab != widget.initialTab &&
        ['employees', 'attendance', 'payroll'].contains(widget.initialTab)) {
      _tab = widget.initialTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    if (!repo.canManageStock) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Team & payroll'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.tr(
                'Team, attendance and payroll records are available to the studio owner and managers.',
              ),
            ),
          ),
        ),
      );
    }
    final rows = repo
        .records(_tab)
        .where(
          (r) =>
              (_tab != 'attendance' || r['date'] == _date) &&
              '${r['name'] ?? r['employeeName'] ?? repo.records('employees').where((e) => e['id'] == r['employeeId']).firstOrNull?['name'] ?? ''}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
        )
        .toList();
    rows.sort(
      (a, b) => _tab == 'employees'
          ? (a['name'] as String).compareTo(b['name'])
          : '${b['issuedAt'] ?? b['date']}'.compareTo(
              '${a['issuedAt'] ?? a['date']}',
            ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Team & payroll')),
        actions: [
          IconButton(
            tooltip: context.tr('Workspace access'),
            onPressed: () => context.push('/team-access'),
            icon: const Icon(Icons.manage_accounts_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              eyebrow: context.tr('The people behind the craft'),
              title: context.tr('A team, in good order.'),
              subtitle: context.tr(
                'Employee records, attendance and reviewed payroll.',
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final e in {
                  'employees': 'Employees',
                  'attendance': 'Attendance',
                  'payroll': 'Payroll',
                }.entries)
                  ChoiceChip(
                    label: Text(context.tr(e.value)),
                    selected: _tab == e.key,
                    onSelected: (_) => setState(() {
                      _tab = e.key;
                      _limit = 100;
                    }),
                  ),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(
                    _tab == 'employees'
                        ? context.tr('New employee')
                        : _tab == 'attendance'
                        ? context.tr('Record attendance')
                        : context.tr('Prepare payroll'),
                  ),
                  onPressed: () => _tab == 'employees'
                      ? employeeForm(context, repo)
                      : _tab == 'attendance'
                      ? attendanceForm(context, repo)
                      : payrollForm(context, repo),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                labelText: context.tr('Search employees'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            if (_tab == 'attendance')
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.calendar_month),
                  label: Text(_date),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.parse(_date),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) setState(() => _date = dateOnly(date));
                  },
                ),
              ),
            const SizedBox(height: 20),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(context.tr('No records match this view.')),
              ),
            for (final r in rows.take(_limit))
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_tab == 'employees') ...[
                        Text(
                          r['name'],
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text('${r['role']} · ${r['phone']}'),
                        Text(
                          '${formatMoney(r['rateCents'], currency: r['currency'])} / ${r['payBasis'] == 'daily' ? context.tr('working day') : context.tr('month')}',
                        ),
                        Text(
                          '${context.tr('Start: {date}', {'date': r['startDate']})}${r['archived'] == true ? ' · ${context.tr('Archived')}' : ''}',
                        ),
                        TextButton(
                          onPressed: () => employeeForm(context, repo, r),
                          child: Text(context.tr('Edit employee')),
                        ),
                      ] else if (_tab == 'attendance') ...[
                        Text(
                          repo
                                  .records('employees')
                                  .where((e) => e['id'] == r['employeeId'])
                                  .firstOrNull?['name'] ??
                              context.tr('Employee'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${r['date']} · ${context.tr('${r['status']}')}${r['status'] == 'leave'
                              ? r['paid'] == true
                                    ? ' · ${context.tr('paid')}'
                                    : ' · ${context.tr('unpaid')}'
                              : ''}',
                        ),
                        if ((r['note'] as String? ?? '').isNotEmpty)
                          Text(r['note']),
                      ] else ...[
                        Text(
                          '${r['employeeName']} · ${r['month']}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${context.tr('Net pay: {amount}', {'amount': formatMoney(r['netCents'], currency: r['currency'])})} · ${context.tr('${r['status']}')}',
                        ),
                        Text(
                          context.tr(
                            'Base {base} + additions {additions} − deductions {deductions}',
                            {
                              'base': formatMoney(
                                r['baseCents'],
                                currency: r['currency'],
                              ),
                              'additions': formatMoney(
                                r['additionsCents'],
                                currency: r['currency'],
                              ),
                              'deductions': formatMoney(
                                r['deductionsCents'],
                                currency: r['currency'],
                              ),
                            },
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  openFinancialDocument(context, 'payslip', r),
                              child: Text(context.tr('Payslip PDF')),
                            ),
                            if (r['status'] == 'issued')
                              TextButton(
                                onPressed: () =>
                                    markPayrollPaid(context, repo, r['id']),
                                child: Text(context.tr('Record payment')),
                              ),
                            if (r['status'] == 'issued')
                              TextButton(
                                onPressed: () => voidFinanceRecord(
                                  context,
                                  repo,
                                  'payroll',
                                  r['id'],
                                ),
                                child: Text(context.tr('Void unpaid payroll')),
                              ),
                          ],
                        ),
                        if (r['voidReason'] != null)
                          Text(
                            context.tr('Void reason: {reason}', {
                              'reason': r['voidReason'],
                            }),
                          ),
                        if (r['paymentReference'] != null)
                          Text(
                            context.tr('Payment reference: {ref}', {
                              'ref': r['paymentReference'],
                            }),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            if (rows.length > _limit)
              TextButton(
                onPressed: () => setState(() => _limit += 100),
                child: Text(context.tr('Show more records')),
              ),
          ],
        ),
      ),
    );
  }
}
