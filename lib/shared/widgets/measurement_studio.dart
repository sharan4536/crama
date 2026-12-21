import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/data/business_models.dart';
import '../../core/l10n/crama_l10n.dart';
import '../../core/theme/crama_colors.dart';

const _signal = Color(0xFFBD4949);
String? measurementError(String key, String? text, bool cm) {
  final value = double.tryParse(text?.trim() ?? '');
  final zeroAllowed = RegExp(
    r'(^|_)(sleeveLength|frontNeck|backNeck)$',
  ).hasMatch(key);
  return value == null ||
          !value.isFinite ||
          value < 0 ||
          (value == 0 && !zeroAllowed) ||
          value > (cm ? 1016 : 400)
      ? cm
            ? 'Enter a measurement from 0 to 1016 cm.'
            : 'Enter a measurement from 0 to 400 inches.'
      : null;
}

/// All editing surfaces use the owner's controllers; no duplicate measurement state.
class MeasurementStudio extends StatefulWidget {
  final Garment garment;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onChanged;
  final bool centimetres;
  final ValueChanged<bool>? onUnitChanged;
  final String keyPrefix;
  final bool readOnly;
  const MeasurementStudio({
    super.key,
    required this.garment,
    required this.controllers,
    required this.onChanged,
    this.centimetres = false,
    this.onUnitChanged,
    this.keyPrefix = 'measurement',
    this.readOnly = false,
  });
  @override
  State<MeasurementStudio> createState() => _MeasurementStudioState();
}

class _MeasurementStudioState extends State<MeasurementStudio> {
  String? _active, _hover;
  bool _back = false;
  final _focus = <String, FocusNode>{};
  final _anchors = <String, GlobalKey>{};
  List<String> get fields => widget.garment.requiredMeasurements;
  String group(String key) =>
      widget.garment.recipe == 'set' && key.contains('_')
      ? key.substring(0, key.indexOf('_'))
      : '';
  String label(String key) => widget.garment.label(key).split(' · ').last;
  String groupLabel(String key) => widget.garment.label(key).split(' · ').first;
  bool filled(String key) =>
      measurementError(
        key,
        widget.controllers[key]?.text,
        widget.centimetres,
      ) ==
      null;
  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  void select(String key, {bool focus = false}) {
    setState(() {
      _active = key;
      if (_base(key) == 'backNeck') _back = true;
      if (_base(key) == 'frontNeck') _back = false;
    });
    if (focus) {
      _focus[key]?.requestFocus();
      final target = _anchors[key]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
          alignment: .35,
        );
      }
    }
  }

  Future<void> edit(String key, bool compact) async {
    select(key);
    if (widget.readOnly) return;
    if (!compact) {
      select(key, focus: true);
      return;
    }
    final form = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(label(key)),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(context.tr(_guide(key))),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('active-measurement-input'),
                controller: widget.controllers[key],
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: context.tr(label(key)),
                  suffixText: widget.centimetres ? 'cm' : 'in',
                ),
                validator: (s) {
                  final err = measurementError(key, s, widget.centimetres);
                  return err == null ? null : context.tr(err);
                },
                onChanged: (_) {
                  widget.onChanged();
                  if (mounted) setState(() {});
                },
                onFieldSubmitted: (_) {
                  if (form.currentState!.validate()) Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (form.currentState!.validate()) Navigator.pop(context);
                  },
                  child: Text(context.tr('Save measurement')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty) {
      return Text(context.tr('This item does not require body measurements.'));
    }
    if (!fields.contains(_active)) {
      final firstGroup = fields.where((k) => group(k) == group(fields.first));
      _active =
          firstGroup.where((k) => _base(k) == 'chest').firstOrNull ??
          firstGroup.where((k) => _base(k) == 'waist').firstOrNull ??
          fields.first;
    }
    for (final k in fields) {
      _anchors.putIfAbsent(k, () => GlobalKey());
      _focus.putIfAbsent(
        k,
        () => FocusNode()
          ..addListener(() {
            if (mounted && _focus[k]!.hasFocus && _active != k) select(k);
          }),
      );
    }
    return AnimatedBuilder(
      animation: Listenable.merge([
        for (final k in fields)
          if (widget.controllers[k] != null) widget.controllers[k]!,
      ]),
      builder: (context, _) {
        final completed = fields.where(filled).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 20,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: completed == fields.length
                          ? CramaColors.tertiary
                          : CramaColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.readOnly
                          ? context.tr('{total} saved measurements', {
                              'total': '${fields.length}',
                            })
                          : context.tr('{done} of {total} measurements', {
                              'done': '$completed',
                              'total': '${fields.length}',
                            }),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                if (widget.onUnitChanged != null)
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('in')),
                      ButtonSegment(value: true, label: Text('cm')),
                    ],
                    selected: {widget.centimetres},
                    onSelectionChanged: (v) => widget.onUnitChanged!(v.first),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.garment.recipe == 'set')
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in fields.map(group).toSet())
                      ChoiceChip(
                        label: Text(
                          context.tr(
                            groupLabel(fields.firstWhere((k) => group(k) == g)),
                          ),
                        ),
                        selected: group(_active!) == g,
                        onSelected: (_) =>
                            select(fields.firstWhere((k) => group(k) == g)),
                      ),
                  ],
                ),
              ),
            LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxWidth < 760;
                final illustrated = fields
                    .where((k) => group(k) == group(_active!))
                    .toList();
                final figure = Container(
                  decoration: BoxDecoration(
                    color: CramaColors.surface,
                    border: Border.all(color: CramaColors.outlineVariant),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              context.tr('THE MEASUREMENT MAP'),
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: context.isIndicLocale ? 0 : 1.5,
                                color: CramaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (!illustrated.every(
                            (k) => _base(k).startsWith('drape'),
                          ))
                            IconButton(
                              key: const Key('measurement-view-toggle'),
                              tooltip: _back
                                  ? context.tr('Show front')
                                  : context.tr('Show back'),
                              onPressed: () => setState(() => _back = !_back),
                              icon: const Icon(
                                Icons.flip_camera_android_outlined,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: compact ? 410 : 490,
                        width: double.infinity,
                        child: _BodyMap(
                          recipe: widget.garment.recipe == 'set'
                              ? (illustrated.any((k) => _base(k) == 'underBust')
                                    ? 'blouse'
                                    : illustrated.any(
                                        (k) => _base(k) == 'chest',
                                      )
                                    ? 'top'
                                    : illustrated.any(
                                        (k) => _base(k) == 'inseam',
                                      )
                                    ? 'trousers'
                                    : 'skirt')
                              : widget.garment.recipe,
                          keys: illustrated,
                          active: _active!,
                          hover: _hover,
                          back: _back,
                          controllers: widget.controllers,
                          centimetres: widget.centimetres,
                          label: label,
                          onHover: (k) => setState(() => _hover = k),
                          onSelect: (k) => edit(k, compact),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: _signal,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.readOnly
                                  ? context.tr(
                                      'Select a point to view its saved measurement',
                                    )
                                  : compact
                                  ? context.tr(
                                      'Tap a point to enter a measurement',
                                    )
                                  : context.tr(
                                      'Hover to explore · click a point to enter',
                                    ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: CramaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CramaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(label(_hover ?? _active!)),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              context.tr(_guide(_hover ?? _active!)),
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: CramaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
                final inputs = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.readOnly
                          ? context.tr('Saved measurements, at a glance.')
                          : context.tr('A fit that feels personal.'),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.readOnly
                          ? context.tr(
                              'Select a point to highlight the corresponding saved value. Switching units changes the display only.',
                            )
                          : context.tr(
                              'Select a body point or enter a value below. Keep the tape comfortable and follow your tailor’s measuring method.',
                            ),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: CramaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final k in fields)
                      Padding(
                        key: _anchors[k],
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MouseRegion(
                          onEnter: (_) => setState(() => _hover = k),
                          onExit: (_) => setState(() => _hover = null),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: (_active == k || _hover == k)
                                  ? _signal.withValues(alpha: .07)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TextFormField(
                              key: Key('${widget.keyPrefix}-$k'),
                              controller: widget.controllers[k],
                              readOnly: widget.readOnly,
                              focusNode: _focus[k],
                              onTap: () => select(k),
                              onChanged: (_) {
                                widget.onChanged();
                                setState(() => _active = k);
                              },
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: widget.garment
                                    .label(k)
                                    .split(' · ')
                                    .map(context.tr)
                                    .join(' · '),
                                suffixText: widget.centimetres ? 'cm' : 'in',
                                prefixIcon: Icon(
                                  filled(k)
                                      ? Icons.check_circle_outline
                                      : Icons.straighten_rounded,
                                  size: 18,
                                  color: _active == k
                                      ? _signal
                                      : CramaColors.onSurfaceVariant,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: _signal,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              validator: (s) {
                                final err = measurementError(
                                  k,
                                  s,
                                  widget.centimetres,
                                );
                                return err == null ? null : context.tr(err);
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                );
                if (compact) {
                  return Column(
                    children: [figure, const SizedBox(height: 28), inputs],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: math.min(420, box.maxWidth * .46),
                      child: figure,
                    ),
                    const SizedBox(width: 32),
                    Expanded(child: inputs),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

bool _leftPin(String key) => [
  'head',
  'chest',
  'upperBust',
  'hips',
  'thigh',
  'knee',
  'armhole',
].contains(_base(key));
String _base(String key) => key.split('_').last;
String _guide(String key) => switch (_base(key)) {
  'chest' || 'upperBust' || 'underBust' =>
    'Keep the tape level around the indicated bust / chest line. Use the exact line required by your garment template.',
  'waist' => 'Measure around the natural waist without pulling the tape tight.',
  'hips' =>
    'Measure around the fullest part of the hips, keeping the tape level.',
  'shoulder' =>
    'Measure across the shoulders using your tailor’s shoulder points.',
  'inseam' =>
    'Measure the inside leg from the crotch point to the intended trouser hem.',
  'length' || 'topLength' || 'bottomLength' =>
    'Enter the finished garment length from the agreed start point to the intended hem. The diagram is a guide to the area.',
  'sleeveLength' =>
    'Measure from the shoulder point to the desired sleeve hem. Enter zero for sleeveless.',
  'sleeveRound' || 'armhole' =>
    'Measure the indicated arm circumference / armhole using the garment’s required method.',
  'frontNeck' || 'backNeck' =>
    'Measure the desired neck depth from the agreed shoulder / neck reference. Enter zero when appropriate.',
  'bustPoint' || 'bustDistance' =>
    'Use the bust-point positions required by your tailor; depth and spacing are different measurements.',
  'thigh' || 'knee' || 'ankle' =>
    'Measure around the indicated leg line. Record body circumference rather than a flat garment width.',
  'rise' =>
    'Use your tailor’s rise measurement method. Front rise, back rise and full crotch length are different.',
  'head' => 'Measure around the head at the intended headwear line.',
  'drapeLength' || 'drapeWidth' =>
    'Measure the finished fabric / drape dimensions, rather than a body circumference.',
  _ =>
    'Follow the measurement label and your tailor’s instructions. Custom fields may not have a body location.',
};

Offset? _point(String key, {String recipe = 'unsupported'}) =>
    switch (_base(key)) {
      'head' => const Offset(160, 52),
      'frontNeck' || 'backNeck' => const Offset(160, 101),
      'shoulder' => const Offset(160, 120),
      'upperBust' => const Offset(160, 148),
      'chest' || 'bustDistance' => const Offset(160, 169),
      'underBust' => const Offset(160, 190),
      'waist' => const Offset(160, 228),
      'hips' => const Offset(160, 282),
      'sleeveLength' => const Offset(94, 209),
      'sleeveRound' => const Offset(106, 171),
      'armhole' => const Offset(124, 148),
      'bustPoint' => const Offset(175, 151),
      'length' => Offset(
        214,
        recipe == 'blouse'
            ? 244
            : recipe == 'top'
            ? 344
            : 417,
      ),
      'topLength' => const Offset(205, 208),
      'bottomLength' => const Offset(202, 422),
      'inseam' => const Offset(160, 387),
      'thigh' => const Offset(145, 325),
      'knee' => const Offset(143, 387),
      'ankle' => const Offset(144, 471),
      'rise' => const Offset(160, 257),
      'drapeLength' => const Offset(160, 360),
      'drapeWidth' => const Offset(160, 155),
      _ => null,
    };

double _hitDistance(String key, Offset p, String recipe) {
  final at = _point(key, recipe: recipe)!;
  return math.min(
    (at - p).distanceSquared,
    (Offset(320 - at.dx, at.dy) - p).distanceSquared,
  );
}

class _BodyMap extends StatelessWidget {
  final String recipe;
  final List<String> keys;
  final String active;
  final String? hover;
  final bool back, centimetres;
  final Map<String, TextEditingController> controllers;
  final String Function(String) label;
  final ValueChanged<String?> onHover;
  final ValueChanged<String> onSelect;
  const _BodyMap({
    required this.recipe,
    required this.keys,
    required this.active,
    required this.hover,
    required this.back,
    required this.controllers,
    required this.centimetres,
    required this.label,
    required this.onHover,
    required this.onSelect,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = math.min(box.maxWidth / 320, box.maxHeight / 520),
          dx = (box.maxWidth - 320 * scale) / 2;
      final pins = <String>[];
      for (final k in [
        active,
        for (final base in [
          'head',
          'shoulder',
          'chest',
          'waist',
          'hips',
          'thigh',
          'knee',
          'ankle',
          'drapeLength',
          'drapeWidth',
        ])
          ...keys.where((k) => _base(k) == base),
        ...keys,
      ]) {
        final p = _point(k, recipe: recipe);
        if (p != null &&
            !pins.contains(k) &&
            pins.every(
              (v) =>
                  _leftPin(v) != _leftPin(k) ||
                  (_point(v, recipe: recipe)!.dy - p.dy).abs() > 48 / scale,
            ) &&
            pins.length < 7) {
          pins.add(k);
        }
      }
      final drape = keys.every((k) => _base(k).startsWith('drape'));
      return MouseRegion(
        onExit: (_) => onHover(null),
        onHover: (event) {
          final p = Offset(
            (event.localPosition.dx - dx) / scale,
            event.localPosition.dy / scale,
          );
          if (p.dx < 60 || p.dx > 260) {
            return;
          }
          final candidates =
              keys.where((k) => _point(k, recipe: recipe) != null).toList()
                ..sort(
                  (a, b) => _hitDistance(
                    a,
                    p,
                    recipe,
                  ).compareTo(_hitDistance(b, p, recipe)),
                );
          onHover(
            candidates.isNotEmpty &&
                    _hitDistance(candidates.first, p, recipe) < 45 * 45
                ? candidates.first
                : null,
          );
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const Key('measurement-body-canvas'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (event) {
                  final p = Offset(
                    (event.localPosition.dx - dx) / scale,
                    event.localPosition.dy / scale,
                  );
                  final candidates =
                      keys
                          .where((k) => _point(k, recipe: recipe) != null)
                          .toList()
                        ..sort(
                          (a, b) => _hitDistance(
                            a,
                            p,
                            recipe,
                          ).compareTo(_hitDistance(b, p, recipe)),
                        );
                  if (candidates.isNotEmpty &&
                      _hitDistance(candidates.first, p, recipe) < 55 * 55) {
                    onSelect(candidates.first);
                  }
                },
                child: Semantics(
                  label: _point(hover ?? active, recipe: recipe) == null
                      ? 'Custom measurement: ${label(hover ?? active)}'
                      : '${label(hover ?? active)} highlighted on measurement map',
                  image: true,
                  child: CustomPaint(
                    painter: _BodyPainter(
                      active: hover ?? active,
                      back: back,
                      drape: drape,
                      recipe: recipe,
                      lower:
                          keys.any((k) => _base(k) == 'inseam') &&
                          !keys.any((k) => _base(k) == 'chest'),
                      pins: pins,
                      scale: scale,
                      dx: dx,
                    ),
                  ),
                ),
              ),
            ),
            for (var i = 0; i < pins.length; i++)
              Positioned(
                left: _leftPin(pins[i]) ? 0 : null,
                right: _leftPin(pins[i]) ? null : 0,
                top: (_point(pins[i], recipe: recipe)!.dy * scale - 20).clamp(
                  0,
                  box.maxHeight - 44,
                ),
                child: Semantics(
                  button: true,
                  selected: active == pins[i],
                  label: 'Select ${label(pins[i])} measurement',
                  child: MouseRegion(
                    onEnter: (_) => onHover(pins[i]),
                    onExit: (_) => onHover(null),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: ValueKey('body-point-${pins[i]}'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelect(pins[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          constraints: const BoxConstraints(
                            minWidth: 68,
                            maxWidth: 110,
                            minHeight: 44,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: hover == pins[i] || active == pins[i]
                                ? _signal
                                : CramaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: hover == pins[i] || active == pins[i]
                                  ? _signal
                                  : CramaColors.outlineVariant,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controllers[pins[i]]?.text.isNotEmpty == true
                                    ? '${controllers[pins[i]]!.text} ${centimetres ? 'cm' : 'in'}'
                                    : '—',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: hover == pins[i] || active == pins[i]
                                      ? Colors.white
                                      : CramaColors.onSurface,
                                ),
                              ),
                              Text(
                                label(pins[i]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: hover == pins[i] || active == pins[i]
                                      ? Colors.white
                                      : CramaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  drape
                      ? 'FABRIC DIMENSIONS'
                      : back
                      ? 'BACK VIEW · ILLUSTRATIVE'
                      : 'FRONT VIEW · ILLUSTRATIVE',
                  style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: 2,
                    color: CramaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _BodyPainter extends CustomPainter {
  final String active, recipe;
  final bool back, drape, lower;
  final List<String> pins;
  final double scale, dx;
  const _BodyPainter({
    required this.active,
    required this.recipe,
    required this.back,
    required this.drape,
    required this.lower,
    required this.pins,
    required this.scale,
    required this.dx,
  });
  Path silhouette() => Path()
    ..addOval(const Rect.fromLTWH(140, 20, 40, 65))
    ..moveTo(149, 81)
    ..lineTo(149, 99)
    ..cubicTo(139, 106, 116, 104, 111, 122)
    ..cubicTo(105, 144, 107, 166, 98, 189)
    ..lineTo(76, 247)
    ..lineTo(66, 262)
    ..quadraticBezierTo(63, 269, 68, 270)
    ..lineTo(77, 263)
    ..lineTo(72, 278)
    ..quadraticBezierTo(73, 284, 78, 279)
    ..lineTo(89, 261)
    ..lineTo(94, 248)
    ..cubicTo(110, 222, 117, 199, 123, 178)
    ..cubicTo(129, 192, 132, 207, 131, 221)
    ..cubicTo(127, 241, 119, 260, 121, 282)
    ..cubicTo(120, 308, 127, 348, 131, 374)
    ..cubicTo(126, 401, 134, 432, 138, 466)
    ..lineTo(133, 480)
    ..quadraticBezierTo(131, 487, 143, 486)
    ..lineTo(154, 483)
    ..lineTo(154, 466)
    ..lineTo(157, 389)
    ..lineTo(160, 306)
    ..lineTo(163, 389)
    ..lineTo(166, 466)
    ..lineTo(166, 483)
    ..lineTo(177, 486)
    ..quadraticBezierTo(189, 487, 187, 480)
    ..lineTo(182, 466)
    ..cubicTo(186, 432, 194, 401, 189, 374)
    ..cubicTo(193, 348, 200, 308, 199, 282)
    ..cubicTo(201, 260, 193, 241, 189, 221)
    ..cubicTo(188, 207, 191, 192, 197, 178)
    ..cubicTo(203, 199, 210, 222, 226, 248)
    ..lineTo(231, 261)
    ..lineTo(242, 279)
    ..quadraticBezierTo(247, 284, 248, 278)
    ..lineTo(243, 263)
    ..lineTo(252, 270)
    ..quadraticBezierTo(257, 269, 254, 262)
    ..lineTo(244, 247)
    ..lineTo(222, 189)
    ..cubicTo(213, 166, 215, 144, 209, 122)
    ..cubicTo(204, 104, 181, 106, 171, 99)
    ..lineTo(171, 81)
    ..close();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(dx, 0);
    canvas.scale(scale);
    final body = drape
        ? (Path()..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(100, 120, 120, 280),
              const Radius.circular(8),
            ),
          ))
        : silhouette();
    final fill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFEAE4DC), Color(0xFFBEB4A9), Color(0xFFE1D9CF)],
      ).createShader(const Rect.fromLTWH(65, 20, 190, 470));
    canvas.drawOval(
      const Rect.fromLTWH(110, 486, 100, 9),
      Paint()..color = CramaColors.outlineVariant.withValues(alpha: .4),
    );
    canvas.drawPath(body, fill);
    final point = _point(active, recipe: recipe);
    if (point != null) {
      canvas.save();
      canvas.clipPath(body);
      final rect = switch (_base(active)) {
        'head' => const Rect.fromLTWH(135, 20, 50, 65),
        'sleeveLength' ||
        'sleeveRound' ||
        'armhole' => const Rect.fromLTWH(65, 112, 64, 166),
        'length' =>
          recipe == 'blouse'
              ? const Rect.fromLTWH(120, 110, 80, 120)
              : recipe == 'top'
              ? const Rect.fromLTWH(120, 110, 80, 240)
              : lower
              ? const Rect.fromLTWH(120, 228, 80, 258)
              : const Rect.fromLTWH(120, 110, 80, 376),
        'bottomLength' || 'inseam' => const Rect.fromLTWH(120, 282, 80, 204),
        'topLength' => const Rect.fromLTWH(120, 110, 80, 120),
        'rise' => const Rect.fromLTWH(120, 223, 80, 80),
        'drapeLength' => const Rect.fromLTWH(100, 120, 120, 280),
        'drapeWidth' => const Rect.fromLTWH(100, 120, 120, 45),
        _ => Rect.fromLTWH(110, point.dy - 14, 100, 28),
      };
      canvas.drawRect(rect, Paint()..color = _signal.withValues(alpha: .38));
      if (['sleeveLength', 'sleeveRound', 'armhole'].contains(_base(active))) {
        canvas.drawRect(
          Rect.fromLTRB(
            320 - rect.right,
            rect.top,
            320 - rect.left,
            rect.bottom,
          ),
          Paint()..color = _signal.withValues(alpha: .38),
        );
      }
      canvas.restore();
    }
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFF8F837B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    if (!drape) {
      final detail = Paint()
        ..color = const Color(0xFF9E9189)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8;
      canvas.drawPath(
        Path()
          ..moveTo(130, 166)
          ..quadraticBezierTo(143, back ? 175 : 184, 157, 170)
          ..moveTo(163, 170)
          ..quadraticBezierTo(177, back ? 175 : 184, 190, 166)
          ..moveTo(130, 282)
          ..quadraticBezierTo(160, 296, 190, 282)
          ..moveTo(160, 117)
          ..lineTo(160, back ? 232 : 136),
        detail,
      );
      canvas.drawCircle(
        const Offset(160, 235),
        1,
        Paint()..color = const Color(0xFF9E9189),
      );
    }
    final guide = switch (_base(active)) {
      'length' ||
      'bottomLength' => (const Offset(207, 228), const Offset(207, 474)),
      'topLength' => (const Offset(205, 117), const Offset(205, 228)),
      'inseam' => (const Offset(159, 308), const Offset(159, 472)),
      'rise' => (const Offset(160, 228), const Offset(160, 306)),
      'sleeveLength' => (const Offset(117, 126), const Offset(85, 247)),
      'frontNeck' => (const Offset(160, 99), const Offset(160, 134)),
      'backNeck' => (const Offset(160, 99), const Offset(160, 116)),
      'bustPoint' => (const Offset(175, 118), const Offset(175, 169)),
      'bustDistance' => (const Offset(145, 169), const Offset(175, 169)),
      'drapeLength' => (const Offset(232, 120), const Offset(232, 400)),
      'drapeWidth' => (const Offset(100, 108), const Offset(220, 108)),
      _ => null,
    };
    if (guide != null) {
      final p = Paint()
        ..color = _signal
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(guide.$1, guide.$2, p);
      final d = guide.$2 - guide.$1;
      final tick = Offset(-d.dy, d.dx) / d.distance * 4;
      canvas.drawLine(guide.$1 - tick, guide.$1 + tick, p);
      canvas.drawLine(guide.$2 - tick, guide.$2 + tick, p);
    }
    for (var i = 0; i < pins.length; i++) {
      final p = _point(pins[i], recipe: recipe)!, selected = pins[i] == active;
      final paint = Paint()
        ..color = selected ? _signal : const Color(0xFF9A8980)
        ..strokeWidth = selected ? 1.8 : 1;
      final left = _leftPin(pins[i]),
          edge = left ? 82.0 : 238.0,
          bodyEdge = left ? 125.0 : 195.0;
      canvas.drawLine(Offset(edge, p.dy), Offset(bodyEdge, p.dy), paint);
      for (double x = 128; x < 194 && !(selected && guide != null); x += 6) {
        canvas.drawLine(Offset(x, p.dy), Offset(x + 3, p.dy), paint);
      }
      canvas.drawCircle(Offset(bodyEdge, p.dy), selected ? 3 : 2, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BodyPainter old) =>
      active != old.active ||
      recipe != old.recipe ||
      back != old.back ||
      drape != old.drape ||
      lower != old.lower ||
      scale != old.scale ||
      dx != old.dx ||
      pins.join() != old.pins.join();
}
