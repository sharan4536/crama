import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/fabric_estimator.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';

class FabricPlanner extends StatefulWidget {
  final Garment garment;
  final List<Garment> catalog;
  final Map<String, double> measurements;
  final Map<String, dynamic> options;
  final ValueChanged<Map<String, dynamic>> onChanged;
  const FabricPlanner({
    super.key,
    required this.garment,
    required this.catalog,
    required this.measurements,
    required this.options,
    required this.onChanged,
  });
  @override
  State<FabricPlanner> createState() => _FabricPlannerState();
}

class _FabricPlannerState extends State<FabricPlanner> {
  Map<String, dynamic>? _result;
  String? _error;
  final _invalid = <String>{};
  @override
  void didUpdateWidget(covariant FabricPlanner old) {
    super.didUpdateWidget(old);
    if (jsonEncode(old.measurements) != jsonEncode(widget.measurements) ||
        jsonEncode(old.options) != jsonEncode(widget.options)) {
      _result = null;
    }
  }

  Map<String, dynamic> get options => {
    ...defaultFabricOptions,
    ...widget.options,
  };
  void change(String key, dynamic value) {
    if (key == 'lining' && value == 'None') {
      _invalid.remove('liningWidth');
    }
    widget.onChanged({...options, key: value});
    setState(() {
      _result = null;
      _error = null;
    });
  }

  Widget number(String key, String label, double min, double max) => SizedBox(
    width: 210,
    child: TextFormField(
      key: ValueKey('fabric-$key'),
      initialValue: '${options[key]}',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: context.tr(label)),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (s) {
        final n = double.tryParse(s ?? '');
        return n == null || !n.isFinite || n < min || n > max
            ? context.tr('Use {min}–{max}', {'min': '$min', 'max': '$max'})
            : null;
      },
      onChanged: (s) {
        final n = double.tryParse(s);
        if (n == null || !n.isFinite || n < min || n > max) {
          setState(() {
            _invalid.add(key);
            _result = null;
          });
        } else {
          _invalid.remove(key);
          change(key, n);
        }
      },
    ),
  );
  Widget choice(String key, String label, List<dynamic> values) => SizedBox(
    width: 210,
    child: DropdownButtonFormField<dynamic>(
      key: ValueKey('fabric-$key-${options[key]}'),
      initialValue: values.contains(options[key]) ? options[key] : values.first,
      isExpanded: true,
      decoration: InputDecoration(labelText: context.tr(label)),
      items: values
          .map(
            (v) => DropdownMenuItem(
              value: v,
              child: Text(
                v is String ? context.tr(v) : '$v',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (v) => change(key, v),
    ),
  );
  Widget componentMaterials() => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text(context.tr('Fabric choices for each set component')),
    children: [
      for (final id in widget.garment.components)
        Builder(
          builder: (context) {
            final child = widget.catalog.where((g) => g.id == id).firstOrNull;
            if (child == null) return const SizedBox.shrink();
            final all = Map<String, dynamic>.from(
              options['componentMaterials'] as Map? ?? {},
            );
            final current = <String, dynamic>{
              'mainFabric': options['mainFabric'],
              'mainWidth': options['mainWidth'],
              'lining': options['lining'],
              ...Map<String, dynamic>.from(all[id] as Map? ?? {}),
            };
            void update(String k, dynamic v) {
              change('componentMaterials', {
                ...all,
                id: {...current, k: v},
              });
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: 210,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('$id-${current['mainFabric']}'),
                          initialValue: current['mainFabric'],
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: context.tr('Main fabric'),
                          ),
                          items: fabricNames
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(context.tr(s)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => update('mainFabric', v),
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: TextFormField(
                          key: ValueKey('fabric-component-$id-width'),
                          initialValue: '${current['mainWidth']}',
                          decoration: InputDecoration(
                            labelText: context.tr('Bolt width (cm)'),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (s) {
                            final v = double.tryParse(s ?? '');
                            return v == null || !v.isFinite || v < 45 || v > 300
                                ? context.tr('Use 45–300 cm')
                                : null;
                          },
                          onChanged: (s) {
                            final v = double.tryParse(s);
                            if (v == null || !v.isFinite || v < 45 || v > 300) {
                              setState(() {
                                _invalid.add('component-$id');
                                _result = null;
                              });
                            } else {
                              _invalid.remove('component-$id');
                              update('mainWidth', v);
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('$id-${current['lining']}'),
                          initialValue: current['lining'],
                          decoration: InputDecoration(
                            labelText: context.tr('Lining'),
                          ),
                          items: ['None', 'Partial', 'Full']
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(context.tr(s)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => update('lining', v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final o = options;
    final hasSkirt =
        ['skirt', 'dress'].contains(widget.garment.recipe) ||
        widget.garment.components.any(
          (id) => widget.catalog.any(
            (g) => g.id == id && ['skirt', 'dress'].contains(g.recipe),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        EditorialSectionTitle(context.tr('Design & fabric planning')),
        Text(
          context.tr(
            'Select widths for each bolt. Size/height alone is insufficient: use the actual measurements above. These planning rules do not replace a cutting pattern.',
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 20,
          children: [
            choice('variant', 'Garment variant', widget.garment.variants),
            choice('mainFabric', 'Main fabric', fabricNames),
            number('mainWidth', 'Main fabric width (cm)', 45, 300),
            choice('lining', 'Lining', ['None', 'Partial', 'Full']),
            if (o['lining'] != 'None')
              number('liningWidth', 'Lining width (cm)', 45, 300),
            number(
              'fullness',
              hasSkirt
                  ? 'Circle / flare multiplier'
                  : 'Pattern fullness multiplier',
              0.25,
              3,
            ),
            if (hasSkirt) ...[
              choice('shape', 'Skirt construction', [
                'Circle',
                'Panelled',
                'Gathered',
              ]),
              choice('netLayers', 'Full net skirt layers', [0, 1, 2, 3, 4, 5]),
              number('netWidth', 'Net width (cm)', 45, 300),
              choice('cancanTiers', 'Cancan tiers', [0, 1, 2, 3, 4, 5]),
              number('cancanWidth', 'Cancan width (cm)', 45, 300),
              number('tierHeight', 'Each cancan tier (cm)', 10, 100),
              number('gather', 'Cancan gathering ratio', 1, 4),
            ],
            number('waste', 'Cutting waste (%)', 0, 50),
            number('shrinkage', 'Expected shrinkage (%)', 0, 30),
            number('repeat', 'Extra motif allowance (cm)', 0, 100),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          hasSkirt
              ? context.tr(
                  'Flare: 0.5 = half circle, 1 = full circle, 2 = double circle. Bridal and layered designs often need more; select the actual design. Net layers and cancan tiers are separate materials.',
                )
              : context.tr(
                  'Fullness 1 = regular planning rule. Increase for loose, flared, Patiala or draped designs after pattern review. Fabric width in inches × 2.54 = cm (44 in = 111.76 cm; 60 in = 152.4 cm).',
                ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Include interfacing allowance')),
          value: o['interfacing'] == true,
          onChanged: (v) => change('interfacing', v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Include hem border / lace')),
          value: o['trim'] == true,
          onChanged: (v) => change('trim', v),
        ),
        if (widget.garment.components.isNotEmpty) componentMaterials(),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(context.tr('Design customisations')),
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final entry in const <String, List<String>>{
                  'Neck': [
                    'Round',
                    'V-neck',
                    'Boat',
                    'Square',
                    'Sweetheart',
                    'Halter',
                    'Collar',
                  ],
                  'Sleeve': [
                    'Sleeveless',
                    'Short',
                    'Elbow',
                    'Full',
                    'Puff',
                    'Bell',
                    'Balloon',
                  ],
                  'Opening': ['Front', 'Back', 'Side'],
                  'Closure': ['Hook', 'Zip', 'Button', 'Tie'],
                  'Fit': ['Slim', 'Regular', 'Loose'],
                  'Padding': ['Without padding', 'With padding'],
                  'Embroidery': [
                    'None',
                    'Aari',
                    'Maggam',
                    'Zardosi',
                    'Machine',
                    'Hand',
                  ],
                  'Decorative work': [
                    'None',
                    'Stone',
                    'Mirror',
                    'Beads',
                    'Sequins',
                    'Thread',
                  ],
                  'Occasion': [
                    'Casual',
                    'Festive',
                    'Wedding',
                    'Bridal',
                    'Party',
                  ],
                  'Service': [
                    'New stitching',
                    'Alteration',
                    'Restitching',
                    'Repair',
                  ],
                }.entries)
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      initialValue:
                          (o['design'] as Map?)?[entry.key] as String?,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.tr(entry.key),
                      ),
                      items: entry.value
                          .map(
                            (v) => DropdownMenuItem(
                              value: v,
                              child: Text(context.tr(v)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => change('design', {
                        ...?(o['design'] as Map?)?.cast<String, dynamic>(),
                        entry.key: v,
                      }),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                context.tr(
                  'Design selections are recorded with the order. Change measurements, flare and layers to match the actual pattern; selecting “Bridal” alone does not add material. Alterations/repairs require a tailor’s material review.',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _invalid.isNotEmpty
              ? null
              : () {
                  setState(() {
                    try {
                      _result = estimateFabric(
                        widget.garment,
                        widget.measurements,
                        o,
                        widget.catalog,
                      );
                      _error = null;
                    } catch (e) {
                      _result = null;
                      _error = e is FormatException
                          ? e.message
                          : 'Check the garment measurements and fabric settings.';
                    }
                  });
                },
          icon: const Icon(Icons.straighten),
          label: Text(context.tr('Calculate fabric estimate')),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              context.tr(_error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (_result != null) FabricEstimateView(plan: _result!),
      ],
    );
  }
}

class FabricEstimateView extends StatelessWidget {
  final Map<String, dynamic> plan;
  const FabricEstimateView({super.key, required this.plan});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 24),
      EditorialSectionTitle(context.tr('Estimated material list')),
      for (final r in plan['rows'] as List)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CramaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('${r['material']}')} · ${(r['metres'] as num).toStringAsFixed(2)}–${(r['upperMetres'] as num).toStringAsFixed(2)} m',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${r['component']}${r['widthCm'] == 0 ? ' · ${context.tr('linear trim')}' : ' · ${context.tr('{width} cm wide', {'width': '${r['widthCm']}'})}'}',
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    'Cutting allowance before waste: {cut} m. {formula}',
                    {
                      'cut': (r['cutMetres'] as num).toStringAsFixed(2),
                      'formula': r['formula'],
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      Text(plan['allowance'] as String),
      const SizedBox(height: 12),
      for (final w in plan['warnings'] as List)
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('• $w')),
      Text(
        context.tr(
          'Widths and material types differ: the lines are not interchangeable. Buttons, zips, cups/padding, thread and embroidery consumables require a separate notions list.',
        ),
      ),
    ],
  );
}
