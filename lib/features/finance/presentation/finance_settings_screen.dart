import 'package:flutter/material.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/finance_models.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/operation_form.dart';

class FinanceSettingsScreen extends StatelessWidget {
  const FinanceSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), settings = repo.financeSettings;
    return Scaffold(
      appBar: AppBar(title: const Text('Country, currency & tax')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const EditorialHeader(
                  eyebrow: 'Your business preferences',
                  title: 'The right settings for your studio.',
                  subtitle:
                      'Choose country, currency, business time zone and invoice tax treatment.',
                ),
                const SizedBox(height: 24),
                CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Country: ${countryChoices[settings['country']] ?? settings['country']}',
                      ),
                      Text('New-record currency: ${repo.currency}'),
                      Text('Business time zone: ${settings['timeZone']}'),
                      Text('Invoice prefix: ${settings['invoicePrefix']}'),
                      Text(
                        'Tax: ${settings['taxMode'] == 'inclusive' ? '${settings['taxLabel']} · ${(settings['taxBps'] as int) / 100}% included in quoted total' : 'No tax applied'}',
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Currency changes apply to new records only. Historical amounts are never converted or relabelled. Set the tax rate your business uses; country selection does not choose a tax rate or file returns.',
                      ),
                      const SizedBox(height: 20),
                      if (repo.memberRole == 'owner')
                        FilledButton(
                          onPressed: () => _settingsForm(context, repo),
                          child: const Text('Edit finance settings'),
                        )
                      else
                        const Text('Only the owner can edit these settings.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _settingsForm(
  BuildContext context,
  BusinessRepository repo,
) async {
  final s = repo.financeSettings;
  await showOperationForm(
    context,
    title: 'Finance settings',
    help:
        'Select the currency for new records and the correct business time zone. Quoted order totals include any tax configured here. Existing issued documents keep their original settings.',
    fields: [
      OperationField(
        'country',
        'Country',
        value: s['country'],
        choices: countryChoices,
      ),
      OperationField(
        'currency',
        'Currency for new records',
        value: repo.currency,
        choices: currencyChoices,
      ),
      OperationField(
        'timeZone',
        'Business time zone',
        value: s['timeZone'],
        choices: const {
          'UTC': 'UTC',
          'Asia/Kolkata': 'India · Asia/Kolkata',
          'America/New_York': 'US · New York',
          'America/Chicago': 'US · Chicago',
          'America/Denver': 'US · Denver',
          'America/Los_Angeles': 'US · Los Angeles',
          'Europe/London': 'UK · London',
          'Europe/Berlin': 'Germany · Berlin',
          'Europe/Paris': 'France · Paris',
          'Asia/Singapore': 'Singapore',
          'Asia/Dubai': 'UAE · Dubai',
          'Australia/Sydney': 'Australia · Sydney',
          'Australia/Perth': 'Australia · Perth',
          'America/Toronto': 'Canada · Toronto',
          'America/Vancouver': 'Canada · Vancouver',
          'Pacific/Auckland': 'New Zealand · Auckland',
        },
      ),
      OperationField(
        'taxMode',
        'Invoice tax',
        value: s['taxMode'],
        choices: const {
          'none': 'No tax',
          'inclusive': 'Tax included in quoted totals',
        },
      ),
      OperationField(
        'taxLabel',
        'Tax label',
        value: s['taxLabel'],
        required: true,
        maxLength: 40,
      ),
      OperationField(
        'taxRate',
        'Tax rate (%)',
        value: ((s['taxBps'] as int) / 100).toStringAsFixed(2),
        validate: (v) => parseMoney(v) == null || parseMoney(v)! > 10000
            ? 'Enter a rate from 0 to 100, up to two decimals.'
            : null,
      ),
      OperationField(
        'invoicePrefix',
        'Invoice prefix',
        value: s['invoicePrefix'],
        required: true,
        maxLength: 20,
        validate: (v) => !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(v)
            ? 'Use letters, numbers, hyphens or underscores.'
            : null,
      ),
    ],
    save: (v) async {
      await repo.businessAction('PUT', 'finance-settings', {
        ...v,
        'taxBps': parseMoney(v['taxRate']!)!,
      });
    },
  );
}
