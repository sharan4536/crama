import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../staff/presentation/team_access_screen.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/operations_models.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/operation_form.dart';

class BusinessSettingsScreen extends StatelessWidget {
  const BusinessSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context), profile = repo.businessProfile;
    return Scaffold(
      appBar: AppBar(title: const Text('Business profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const EditorialHeader(
                  eyebrow: 'Your business',
                  title: 'The details behind your craft.',
                  subtitle: 'Shared business details for your studio.',
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.push('/finance-settings'),
                      child: const Text('Country, currency & tax'),
                    ),
                    if (repo.canManageStock)
                      OutlinedButton(
                        onPressed: () => context.push('/team-access'),
                        child: const Text('Workspace access'),
                      ),
                    if (!repo.isDemo)
                      OutlinedButton(
                        onPressed: () => joinStudioForm(context, repo),
                        child: const Text('Join invited studio'),
                      ),
                    if (repo.onSwitchWorkspace != null)
                      OutlinedButton(
                        onPressed: repo.onSwitchWorkspace,
                        child: const Text('Switch studio'),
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
                        'Address: ${profile.address.isEmpty ? 'Not set' : profile.address}',
                      ),
                      Text(
                        'Phone: ${profile.phone.isEmpty ? 'Not set' : profile.phone}',
                      ),
                      Text(
                        'Email: ${profile.email.isEmpty ? 'Not set' : profile.email}',
                      ),
                      Text(
                        'Tax identifier: ${profile.taxId.isEmpty ? 'Not set' : profile.taxId}',
                      ),
                      const SizedBox(height: 16),
                      Text('Workspace currency: ${repo.currency}'),
                      const Text(
                        'Country, currency and tax settings apply to future records. Existing monetary records keep their original currency.',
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
                          child: const Text('Edit business profile'),
                        )
                      else
                        const Text(
                          'Only the studio owner can change these details.',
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
