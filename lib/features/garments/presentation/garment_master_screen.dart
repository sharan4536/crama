import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/fabric_estimator.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/editorial.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/operation_form.dart';
import 'fabric_planner.dart';
import '../../../shared/widgets/measurement_studio.dart';

class GarmentMasterScreen extends StatefulWidget {
  const GarmentMasterScreen({super.key});
  @override
  State<GarmentMasterScreen> createState() => _GarmentMasterScreenState();
}

class _GarmentMasterScreenState extends State<GarmentMasterScreen> {
  String _query = '', _group = 'All';
  bool _archived = false;
  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    final items = repo.garments
        .where(
          (g) =>
              (_archived || !g.archived) &&
              (_group == 'All' || g.category == _group) &&
              '${g.id} ${g.name} ${g.variants.join(' ')}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Garment master'))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          EditorialHeader(
            eyebrow: context.tr('The cutting room'),
            title: context.tr('Every silhouette, considered.'),
            subtitle: context.tr(
              '63 Indian garment and set templates, plus your existing catalogue. Estimates use measurements, individual bolt widths and chosen layers.',
            ),
            action: repo.memberRole == 'owner'
                ? OutlinedButton.icon(
                    onPressed: () => editGarment(context, repo),
                    icon: const Icon(Icons.add),
                    label: Text(context.tr('Custom garment')),
                  )
                : null,
          ),
          const SizedBox(height: 24),
          TextField(
            decoration: InputDecoration(
              labelText: context.tr('Search garments and variants'),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in [
                'All',
                ...repo.garments.map((g) => g.category).toSet(),
              ])
                ChoiceChip(
                  label: Text(c == 'All' ? context.tr('All') : c),
                  selected: _group == c,
                  onSelected: (_) => setState(() => _group = c),
                ),
            ],
          ),
          if (repo.memberRole == 'owner')
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Show deactivated garments')),
              value: _archived,
              onChanged: (v) => setState(() => _archived = v),
            ),
          const SizedBox(height: 16),
          for (final g in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CramaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${g.id} · ${g.name}${g.archived ? ' · ${context.tr('Deactivated')}' : ''}',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text('${g.category} · ${g.variants.join(', ')}'),
                    const SizedBox(height: 8),
                    Text(
                      g.components.isEmpty
                          ? context.tr(
                              '{count} measurement fields · {recipe} rule',
                              {
                                'count': '${g.requiredMeasurements.length}',
                                'recipe': g.recipe,
                              },
                            )
                          : context.tr('Components: {items}', {
                              'items': g.components
                                  .map(
                                    (id) =>
                                        repo.garments
                                            .where((c) => c.id == id)
                                            .firstOrNull
                                            ?.name ??
                                        id,
                                  )
                                  .join(' + '),
                            }),
                    ),
                    Text(
                      g.priceCents == 0
                          ? context.tr('Stitching charge: quote per order')
                          : context.tr('Stitching charge: {amount}', {
                              'amount': formatMoney(
                                g.priceCents,
                                currency: g.currency ?? 'USD',
                              ),
                            }),
                    ),
                    Text(
                      context.tr('Workflow: {steps}', {
                        'steps': g.workflow.join(' → '),
                      }),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        if (!g.archived)
                          FilledButton.tonal(
                            onPressed: () => context.push(
                              '/fabric-estimate?id=${Uri.encodeComponent(g.id)}',
                            ),
                            child: Text(context.tr('Estimate materials')),
                          ),
                        if (repo.memberRole == 'owner') ...[
                          TextButton(
                            onPressed: () => editGarment(context, repo, old: g),
                            child: Text(context.tr('Edit')),
                          ),
                          TextButton(
                            onPressed: () => editGarment(
                              context,
                              repo,
                              old: g,
                              duplicate: true,
                            ),
                            child: Text(context.tr('Duplicate')),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (items.isEmpty) Text(context.tr('No matching garments.')),
        ],
      ),
    );
  }
}

Future<void> editGarment(
  BuildContext context,
  BusinessRepository repo, {
  Garment? old,
  bool duplicate = false,
}) async {
  final base = old ?? garmentMasterCatalog.first;
  final id = old == null || duplicate ? 'custom-${newRequestId()}' : old.id;
  await showOperationForm(
    context,
    title: duplicate
        ? 'Duplicate garment'
        : old == null
        ? 'Custom garment'
        : 'Edit garment',
    help:
        'Measurements: one key=Label per line, in inches internally. Keep fields required by the selected recipe. For sets, enter individual component IDs: measurement fields are generated from their templates. A zero stitching charge means quote per order. Saved changes sync to your studio; existing order snapshots are preserved.',
    fields: [
      OperationField(
        'name',
        'Garment name',
        value: old == null ? '' : '${base.name}${duplicate ? ' copy' : ''}',
        required: true,
        maxLength: 100,
      ),
      OperationField(
        'category',
        'Category / group',
        value: old == null ? 'Custom' : base.category,
        required: true,
        maxLength: 60,
      ),
      OperationField(
        'description',
        'Description',
        value: base.description,
        multiline: true,
        maxLength: 500,
      ),
      OperationField(
        'variants',
        'Variants (comma-separated)',
        value: base.variants.join(', '),
        required: true,
        maxLength: 2000,
      ),
      OperationField(
        'recipe',
        'Estimation recipe',
        value: base.recipe,
        choices: {for (final r in fabricRecipes) r: r},
      ),
      OperationField(
        'measurements',
        'Measurement fields (key=Label)',
        value: base.requiredMeasurements
            .map((k) => '$k=${base.label(k)}')
            .join('\n'),
        multiline: true,
        maxLength: 12000,
      ),
      OperationField(
        'components',
        'Set component IDs (comma-separated)',
        value: base.components.join(', '),
        maxLength: 1000,
      ),
      OperationField(
        'price',
        context.tr('Stitching charge ({currency})', {
          'currency': repo.currency,
        }),
        value:
            ((base.currency == null || base.currency == repo.currency)
                    ? base.priceCents / 100
                    : 0)
                .toStringAsFixed(2),
        required: true,
        validate: (s) => parseMoney(s) == null
            ? 'Enter an amount with up to 2 decimals.'
            : null,
      ),
      OperationField(
        'workflow',
        'Production steps (comma-separated)',
        value: base.workflow.join(', '),
        required: true,
        maxLength: 1500,
      ),
      OperationField(
        'archived',
        'Availability',
        value: base.archived ? 'true' : 'false',
        choices: const {'false': 'Active', 'true': 'Deactivated'},
      ),
    ],
    save: (v) async {
      List<String> split(String k) => v[k]!
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final labels = <String, String>{};
      for (final line
          in v['measurements']!.split('\n').where((s) => s.trim().isNotEmpty)) {
        final i = line.indexOf('=');
        if (i < 1 ||
            !RegExp(
              r'^[a-zA-Z0-9_-]{1,100}$',
            ).hasMatch(line.substring(0, i).trim()) ||
            line.substring(i + 1).trim().isEmpty) {
          throw const BusinessException(
            'Use key=Label for each measurement field.',
          );
        }
        labels[line.substring(0, i).trim()] = line.substring(i + 1).trim();
      }
      final components = split('components');
      if (v['recipe'] == 'set') {
        labels.clear();
        for (final id in components) {
          final child = repo.garments
              .where((g) => g.id == id && g.recipe != 'set')
              .firstOrNull;
          if (child == null) {
            throw const BusinessException(
              'Choose existing individual component IDs.',
            );
          }
          for (final k in child.requiredMeasurements) {
            labels['${id}_$k'] = '${child.name} · ${child.label(k)}';
          }
        }
      }
      await repo.businessAction('PUT', 'garments/$id', {
        'name': v['name'],
        'category': v['category'],
        'description': v['description'],
        'variants': split('variants'),
        'recipe': v['recipe'],
        'measurements': labels.keys.toList(),
        'labels': labels,
        'components': components,
        'priceCents': parseMoney(v['price']!)!,
        'workflow': split('workflow'),
        'archived': v['archived'] == 'true',
      });
    },
  );
}

class FabricEstimateScreen extends StatefulWidget {
  final String garmentId;
  const FabricEstimateScreen({super.key, required this.garmentId});
  @override
  State<FabricEstimateScreen> createState() => _FabricEstimateScreenState();
}

class _FabricEstimateScreenState extends State<FabricEstimateScreen> {
  final _values = <String, TextEditingController>{};
  Map<String, dynamic> _options = {...defaultFabricOptions};
  bool _cm = false, _initialised = false;
  @override
  void dispose() {
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context),
        g = repo.garments.where((g) => g.id == widget.garmentId).firstOrNull;
    if (g == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.tr('Garment not found.'))),
      );
    }
    for (final k in g.requiredMeasurements) {
      _values.putIfAbsent(k, () => TextEditingController());
    }
    if (!_initialised) {
      _options = fabricDefaultsFor(g);
      _initialised = true;
    }
    if (!g.variants.contains(_options['variant'])) {
      _options['variant'] = g.variants.first;
    }
    final measurements = <String, double>{
      for (final e in _values.entries)
        if (double.tryParse(e.value.text) case final double n)
          e.key: n / (_cm ? 2.54 : 1),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('{name} · materials', {'name': g.name})),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            context.tr('Enter actual measurements'),
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(
              'Height and size labels do not uniquely determine a cutting length. Use waist, hips and finished lengths measured by your tailor. For kids, enter the child’s measurements; adult defaults are not applied.',
            ),
          ),
          const SizedBox(height: 24),
          MeasurementStudio(
            key: ValueKey('estimate-studio-${g.id}'),
            garment: g,
            controllers: _values,
            keyPrefix: 'estimate',
            centimetres: _cm,
            onChanged: () => setState(() {}),
            onUnitChanged: (v) => setState(() {
              for (final c in _values.values) {
                final n = double.tryParse(c.text);
                if (n != null) {
                  c.text = (n * (v ? 2.54 : 1 / 2.54)).toStringAsFixed(3);
                }
              }
              _cm = v;
            }),
          ),
          if (g.recipe == 'unsupported')
            Text(
              context.tr(
                'A tailor-entered plan is needed for this legacy garment. Choose a master template to calculate materials.',
              ),
            ),
          FabricPlanner(
            key: ValueKey(g.id),
            garment: g,
            catalog: repo.garments,
            measurements: measurements,
            options: _options,
            onChanged: (v) => setState(() => _options = v),
          ),
        ],
      ),
    );
  }
}
