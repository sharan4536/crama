import 'dart:math' as math;
import 'business_models.dart';

const defaultFabricOptions = <String, dynamic>{
  'variant': 'Regular',
  'shape': 'Circle',
  'mainFabric': 'Cotton',
  'mainWidth': 150.0,
  'lining': 'None',
  'liningWidth': 140.0,
  'netWidth': 150.0,
  'cancanWidth': 90.0,
  'fullness': 1.0,
  'netLayers': 0,
  'cancanTiers': 0,
  'tierHeight': 30.0,
  'gather': 2.0,
  'waste': 10.0,
  'shrinkage': 5.0,
  'repeat': 0.0,
  'interfacing': false,
  'trim': false,
};
const fabricNames = [
  'Cotton',
  'Silk',
  'Georgette',
  'Chiffon',
  'Velvet',
  'Organza',
  'Satin',
  'Crepe',
  'Linen',
  'Brocade',
  'Net',
  'Other',
];
const fabricRecipes = [
  'blouse',
  'top',
  'trousers',
  'skirt',
  'dress',
  'drape',
  'headwrap',
  'jumpsuit',
  'set',
  'unsupported',
];

/// Versioned planning rules, not a cutting pattern or an inventory movement.
Map<String, dynamic> estimateFabric(
  Garment garment,
  Map<String, double> inches,
  Map<String, dynamic> input,
  List<Garment> catalog,
) {
  final o = {...defaultFabricOptions, ...input};
  for (final rule in <String, List<double>>{
    'mainWidth': [45, 300],
    'liningWidth': [45, 300],
    'netWidth': [45, 300],
    'cancanWidth': [45, 300],
    'fullness': [0.25, 3],
    'netLayers': [0, 5],
    'cancanTiers': [0, 5],
    'tierHeight': [10, 100],
    'gather': [1, 4],
    'waste': [0, 50],
    'shrinkage': [0, 30],
    'repeat': [0, 100],
  }.entries) {
    final v = o[rule.key];
    if (v is! num ||
        !v.isFinite ||
        v < rule.value[0] ||
        v > rule.value[1] ||
        (['netLayers', 'cancanTiers'].contains(rule.key) &&
            v != v.roundToDouble())) {
      throw FormatException('Check fabric ${rule.key}.');
    }
  }

  double optionNumber(String key) => (o[key] as num).toDouble();
  final componentMaterials = o['componentMaterials'];
  if (componentMaterials != null) {
    if (componentMaterials is! Map || componentMaterials.length > 10) {
      throw const FormatException('Check component fabrics.');
    }
    for (final v in componentMaterials.values) {
      if (v is! Map ||
          v['mainWidth'] is! num ||
          !(v['mainWidth'] as num).isFinite ||
          v['mainWidth'] < 45 ||
          v['mainWidth'] > 300 ||
          !['None', 'Partial', 'Full'].contains(v['lining'])) {
        throw const FormatException('Check component width and lining.');
      }
    }
  }
  final rows = <Map<String, dynamic>>[];
  final warnings = <String>[
    'Planning estimate only. Confirm the cutting layout with your tailor before buying or cutting.',
    'Measurements are finished garment lengths and body circumferences; seam/hem allowances are added by the rule.',
    'No stock is reserved or deducted by this estimate.',
    'Directional prints, nap, motif matching and embroidery placement may need extra fabric. Use the actual shrinkage test and pattern repeat; allowances are editable planning defaults.',
  ];
  void row(
    String component,
    String material,
    double width,
    double cutCm,
    String formula, {
    bool allowance = true,
  }) {
    final cm = allowance
        ? (cutCm + optionNumber('repeat')) *
              (1 + optionNumber('waste') / 100) /
              (1 - optionNumber('shrinkage') / 100)
        : cutCm;
    final metres = (cm / 25).ceil() / 4;
    rows.add({
      'component': component,
      'material': material,
      'widthCm': width,
      'cutMetres': cutCm / 100,
      'metres': metres,
      'upperMetres': (cm * 1.15 / 25).ceil() / 4,
      'formula': formula,
    });
  }

  void calculate(Garment g, Map<String, double> values, String title) {
    if (g.recipe == 'unsupported') {
      warnings.add(
        '$title needs a tailor-entered material plan; no reliable rule is configured.',
      );
      return;
    }
    for (final k in g.requiredMeasurements) {
      final v = values[k];
      if (v == null ||
          v > 400 ||
          !v.isFinite ||
          v < 0 ||
          (v == 0 && !['sleeveLength', 'frontNeck', 'backNeck'].contains(k))) {
        throw FormatException('Enter ${g.label(k)} to estimate $title.');
      }
    }
    if (g.recipe == 'set') {
      for (final id in g.components) {
        final child = catalog.where((v) => v.id == id).firstOrNull;
        if (child == null || child.recipe == 'set') {
          throw const FormatException(
            'Set components must be individual garments.',
          );
        }
        calculate(child, {
          for (final e in values.entries)
            if (e.key.startsWith('${id}_'))
              e.key.substring(id.length + 1): e.value,
        }, '$title / ${child.name}');
      }
      return;
    }
    double m(String k) => (values[k] ?? 0) * 2.54;
    final materialOverride =
        (o['componentMaterials'] as Map?)?[g.id] as Map? ?? const {};
    final mainWidth =
        (materialOverride['mainWidth'] as num?)?.toDouble() ??
        optionNumber('mainWidth');
    final coverage = materialOverride['lining'] ?? o['lining'];
    final width = mainWidth,
        usable = width - 4,
        flare = optionNumber('fullness');
    double cut = 0, hem = 0, skirtCut = 0;
    String formula = '';
    if (['blouse', 'top'].contains(g.recipe)) {
      final body = math.max(m('chest'), math.max(m('waist'), m('hips'))) + 12;
      final across = (usable / (body / 2 + 4)).floor();
      if (across < 1) {
        throw FormatException(
          '$title body panels need wider fabric or a custom seamed pattern.',
        );
      }
      final bodyRows = (2 / across).ceil();
      final sleeve = m('sleeveLength') == 0 ? 0.0 : m('sleeveLength') + 6;
      cut = bodyRows * (m('length') + 8) * flare + sleeve;
      hem = body * flare;
      formula =
          '$bodyRows body length(s) + sleeve length; 12 cm body ease, 8 cm hem/seams, flare ×${flare.toStringAsFixed(1)}.';
    } else if (g.recipe == 'trousers') {
      final hip = m('hips');
      if (m('inseam') >= m('length')) {
        throw const FormatException(
          'Inseam must be shorter than the outside pant length.',
        );
      }
      final front = math.max(
        (hip / 4 + hip / 24 + 2) * flare,
        m('thigh') / 2 + 3,
      );
      final back = math.max(
        (hip / 4 + hip / 12 + 2) * flare,
        m('thigh') / 2 + 3,
      );
      final pieces = [back, back, front, front];
      final shelves = <double>[];
      for (final piece in pieces) {
        if (piece > usable) {
          throw FormatException(
            '$title leg panel exceeds usable fabric width.',
          );
        }
        final at = shelves.indexWhere((used) => used + piece <= usable);
        if (at < 0) {
          shelves.add(piece);
        } else {
          shelves[at] += piece;
        }
      }
      final lengths = shelves.length;
      cut = lengths * (m('length') + 8) + 25;
      hem = m('ankle') * 2;
      formula =
          '$lengths leg length(s) + 25 cm waistband/pockets. Four conservative leg panels include crotch extension; 8 cm hem/seams.';
      warnings.add(
        '$title: leg-panel packing is conservative; a tailor may nest front/back pieces more efficiently.',
      );
    } else if (['skirt', 'dress', 'jumpsuit'].contains(g.recipe)) {
      final length = g.recipe == 'skirt' ? m('length') : m('bottomLength');
      final radius = (m('waist') + 4) / (2 * math.pi * flare);
      final outer = radius + length + 6;
      hem = 2 * math.pi * outer * flare;
      if (g.recipe == 'jumpsuit') {
        final across = (usable / (m('hips') / 3 + 4)).floor();
        if (across < 1) {
          throw const FormatException('Jumpsuit leg panels need wider fabric.');
        }
        skirtCut = (4 / across).ceil() * (length + 8) + 25;
      } else if (o['shape'] != 'Circle') {
        final desiredHem = math.max(
          m('hips') + 12,
          (m('hips') + 12) * flare * (o['shape'] == 'Gathered' ? 2 : 1.5),
        );
        hem = desiredHem;
        final panelWidth = math.min(usable, desiredHem / 4 + 4);
        final panels = (desiredHem / (panelWidth - 4)).ceil();
        skirtCut =
            (panels / (usable / panelWidth).floor()).ceil() * (length + 8) + 15;
        formula =
            '$panels ${o['shape']} panels; hem ${desiredHem.toStringAsFixed(1)} cm, 8 cm hem/seams and 15 cm waistband allowance.';
      } else if (outer <= usable) {
        final quarters = (4 * flare).ceil();
        skirtCut = (quarters / (usable / outer).floor()).ceil() * outer;
        formula =
            '$quarters quarter-circle bounding squares; waist radius ${radius.toStringAsFixed(1)} cm, outer radius ${outer.toStringAsFixed(1)} cm. Flare ×${flare.toStringAsFixed(1)}.';
      } else {
        final panelWidth = math.min(usable, hem / 8 + 4);
        final panels = (hem / (panelWidth - 4)).ceil();
        skirtCut =
            (panels / (usable / panelWidth).floor()).ceil() * (length + 8);
        formula = '$panels gored panels × skirt length plus 8 cm hem/seams.';
        warnings.add(
          '$title: circle quarters do not fit this width. Estimate assumes a gored/panelled design with extra seams, requiring tailor approval.',
        );
      }
      cut = skirtCut;
      if (g.recipe != 'skirt') {
        final across = (usable / (math.max(m('chest'), m('waist')) / 2 + 10))
            .floor();
        if (across < 1) {
          throw const FormatException('Bodice needs wider fabric.');
        }
        cut +=
            (2 / across).ceil() * (m('topLength') + 8) +
            (m('sleeveLength') == 0 ? 0 : m('sleeveLength') + 6);
        formula += ' Bodice and sleeves estimated separately.';
      }
    } else {
      final across = (usable / (m('drapeWidth') + 4)).floor();
      if (across < 1) {
        throw FormatException(
          '$title finished drape width exceeds fabric width. Choose a wider bolt or a custom joined design.',
        );
      }
      cut = m('drapeLength') + 8;
      hem = 2 * (m('drapeLength') + m('drapeWidth'));
      formula =
          'Specified drape length + 8 cm hems; finished width checked against usable bolt width.';
    }
    row(
      title,
      (materialOverride['mainFabric'] ?? o['mainFabric']) as String,
      width,
      cut,
      formula,
    );
    if (coverage != 'None' && !['drape', 'headwrap'].contains(g.recipe)) {
      final ratio = coverage == 'Partial' ? 0.5 : 1.0;
      final liningCut =
          cut *
          ratio *
          math.max(1.0, (width - 4) / (optionNumber('liningWidth') - 4));
      row(
        title,
        'Lining',
        optionNumber('liningWidth'),
        liningCut,
        '$coverage lining: shell cutting length ×${ratio.toStringAsFixed(1)}, adjusted upwards for a narrower bolt.',
      );
      warnings.add(
        '$title lining is an area-based allowance; verify the independent lining pattern.',
      );
    }
    if (skirtCut > 0 && g.recipe != 'jumpsuit') {
      final netLayers = optionNumber('netLayers');
      if (netLayers > 0) {
        warnings.add(
          '$title net is an area-based width allowance; a narrow bolt may require additional panel seams and an independent cutting layout.',
        );
        final net =
            skirtCut *
            netLayers *
            math.max(1.0, (width - 4) / (optionNumber('netWidth') - 4));
        row(
          title,
          'Net / tulle',
          optionNumber('netWidth'),
          net,
          '${netLayers.toInt()} full skirt layer(s), same flare as shell; conservative width adjustment.',
        );
      }
      final tiers = optionNumber('cancanTiers').toInt();
      if (tiers > 0) {
        final height = optionNumber('tierHeight');
        final length = g.recipe == 'skirt' ? m('length') : m('bottomLength');
        if (tiers * height > length) {
          throw const FormatException(
            'Cancan tier heights exceed skirt length. Reduce tiers or tier height.',
          );
        }
        final strips = ((optionNumber('cancanWidth') - 4) / (height + 4))
            .floor();
        if (strips < 1) {
          throw const FormatException(
            'Cancan bolt is too narrow for this tier height.',
          );
        }
        double tierTotal = 0;
        for (var i = 1; i <= tiers; i++) {
          final circumference =
              m('waist') +
              (hem - m('waist')) *
                  (length - tiers * height + i * height) /
                  length;
          tierTotal += circumference * optionNumber('gather') + 8;
        }
        row(
          title,
          'Cancan',
          optionNumber('cancanWidth'),
          tierTotal / strips,
          '$tiers tier(s), ${height.toStringAsFixed(0)} cm high + 4 cm seams; gather ×${optionNumber('gather')}; $strips strip(s) across bolt. Not full-length layers.',
        );
      }
    }
    if (o['interfacing'] == true && !['drape', 'headwrap'].contains(g.recipe)) {
      row(
        title,
        'Interfacing',
        90,
        25,
        '25 cm planning allowance for waistband/collar/facings; verify actual pattern.',
      );
    }
    if (o['trim'] == true) {
      row(
        title,
        'Border / lace',
        0,
        hem + 20,
        'Hem perimeter + 20 cm joining allowance.',
        allowance: false,
      );
    }
  }

  calculate(garment, inches, garment.name);
  return {
    'version': 1,
    'garmentId': garment.id,
    'options': o,
    'rows': rows,
    'warnings': warnings.toSet().toList(),
    'allowance':
        '${optionNumber('waste')}% cutting waste, ${optionNumber('shrinkage')}% shrinkage and ${optionNumber('repeat')} cm motif-repeat allowance per material/component. Purchase rounded up to 0.25 m. Upper end adds 15% planning uncertainty.',
  };
}

Map<String, dynamic> fabricDefaultsFor(Garment garment) => {
  ...defaultFabricOptions,
  'variant': garment.variants.first,
  if (['W16', 'W11', 'K01'].contains(garment.id)) 'shape': 'Panelled',
};
