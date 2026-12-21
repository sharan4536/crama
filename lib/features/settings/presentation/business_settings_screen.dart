import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../staff/presentation/team_access_screen.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/operations_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/operation_form.dart';

class BusinessSettingsScreen extends StatelessWidget {
  const BusinessSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), profile = repo.businessProfile;
    final currentLang =
        CramaLocale.maybeOf(context)?.currentLanguage ?? CramaLanguage.english;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Business profile'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditorialHeader(
                  eyebrow: context.tr('Your business'),
                  title: context.tr('The details behind your craft.'),
                  subtitle: context.tr(
                    'Shared business details for your studio.',
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showLanguageSelector(context),
                      icon: const Icon(Icons.language_rounded, size: 18),
                      label: Text(
                        '${context.tr('Language')}: ${currentLang.nativeName}',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push('/finance-settings'),
                      child: Text(context.tr('Country, currency & tax')),
                    ),
                    if (repo.canManageStock)
                      OutlinedButton(
                        onPressed: () => context.push('/team-access'),
                        child: Text(context.tr('Workspace access')),
                      ),
                    if (!repo.isDemo)
                      OutlinedButton(
                        onPressed: () => joinStudioForm(context, repo),
                        child: Text(context.tr('Join invited studio')),
                      ),
                    if (repo.onSwitchWorkspace != null)
                      OutlinedButton(
                        onPressed: repo.onSwitchWorkspace,
                        child: Text(context.tr('Switch studio')),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                CramaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        profile.legalName.isEmpty
                            ? repo.studioName
                            : profile.legalName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('Address: {value}', {
                          'value': profile.address.isEmpty
                              ? context.tr('Not set')
                              : profile.address,
                        }),
                      ),
                      Text(
                        context.tr('Phone: {value}', {
                          'value': profile.phone.isEmpty
                              ? context.tr('Not set')
                              : profile.phone,
                        }),
                      ),
                      Text(
                        context.tr('Email: {value}', {
                          'value': profile.email.isEmpty
                              ? context.tr('Not set')
                              : profile.email,
                        }),
                      ),
                      Text(
                        context.tr('Tax identifier: {value}', {
                          'value': profile.taxId.isEmpty
                              ? context.tr('Not set')
                              : profile.taxId,
                        }),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('Workspace currency: {currency}', {
                          'currency': repo.currency,
                        }),
                      ),
                      Text(
                        context.tr(
                          'Country, currency and tax settings apply to future records. Existing monetary records keep their original currency.',
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (repo.memberRole == 'owner')
                        FilledButton(
                          onPressed: () => showOperationForm(
                            context,
                            title: 'Edit business profile',
                            fields: [
                              OperationField(
                                'legalName',
                                'Legal business name',
                                value: profile.legalName.isEmpty
                                    ? repo.studioName
                                    : profile.legalName,
                                required: true,
                                maxLength: 160,
                              ),
                              OperationField(
                                'address',
                                'Business address',
                                value: profile.address,
                                multiline: true,
                                maxLength: 1000,
                              ),
                              OperationField(
                                'phone',
                                'Business phone',
                                value: profile.phone,
                                maxLength: 40,
                              ),
                              OperationField(
                                'email',
                                'Business email',
                                value: profile.email,
                                maxLength: 254,
                                validate: (v) =>
                                    v.isNotEmpty &&
                                        !RegExp(
                                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                        ).hasMatch(v)
                                    ? 'Enter a valid email.'
                                    : null,
                              ),
                              OperationField(
                                'taxId',
                                'Tax identifier (optional)',
                                value: profile.taxId,
                                maxLength: 80,
                              ),
                            ],
                            save: (v) =>
                                repo.saveProfile(BusinessProfile.fromJson(v)),
                          ),
                          child: Text(context.tr('Edit business profile')),
                        )
                      else
                        Text(
                          context.tr(
                            'Only the studio owner can change these details.',
                          ),
                        ),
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
