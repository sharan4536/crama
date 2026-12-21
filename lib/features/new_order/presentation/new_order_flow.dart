import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/fabric_estimator.dart';
import '../../garments/presentation/fabric_planner.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';
import '../../crm/presentation/customer_form_dialog.dart';
import 'steps/choose_customer_step.dart';
import 'steps/select_garment_step.dart';
import 'steps/capture_measurements_step.dart';

class NewOrderFlow extends StatefulWidget {
  final String? draftId;
  const NewOrderFlow({super.key, this.draftId});
  @override
  State<NewOrderFlow> createState() => _NewOrderFlowState();
}

class _NewOrderFlowState extends State<NewOrderFlow> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController(),
      _deposit = TextEditingController(text: '0'),
      _notes = TextEditingController();
  final _measurements = <String, TextEditingController>{};
  late String _draftId;
  String? _customerId, _garmentId, _error;
  String _currency = 'USD';
  bool _cm = false;
  Map<String, dynamic>? _fabricOptions;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  int _step = 0;
  bool _loaded = false, _dirty = false, _busy = false, _allowPop = false;
  Garment? get _garment => StudioScope.of(
    context,
  ).garments.where((item) => item.id == _garmentId).firstOrNull;
  @override
  void initState() {
    super.initState();
    _draftId = widget.draftId ?? 'draft-${newRequestId()}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _currency = StudioScope.of(context).currency;
    final draft = widget.draftId == null
        ? null
        : StudioScope.of(context).draft(widget.draftId!);
    if (draft != null) {
      _fabricOptions = draft.fabricOptions;
      _currency = draft.currency;
      _customerId = draft.customerId;
      _garmentId = draft.garmentId;
      _step = draft.step.clamp(0, 3);
      _dueDate = draft.dueDate ?? _dueDate;
      _price.text = draft.priceCents == null
          ? ''
          : (draft.priceCents! / 100).toStringAsFixed(2);
      _deposit.text = (draft.depositCents / 100).toStringAsFixed(2);
      _notes.text = draft.notes;
      for (final entry in draft.measurements.entries) {
        (_measurements[entry.key] ??= TextEditingController()).text = entry
            .value
            .toString();
      }
    } else if (widget.draftId != null) {
      _error = 'This draft is no longer available. You can start a new order.';
    }
  }

  @override
  void dispose() {
    _price.dispose();
    _deposit.dispose();
    _notes.dispose();
    for (final controller in _measurements.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() => _dirty = true);
  }

  OrderDraft _draft() {
    for (final k in _garment?.requiredMeasurements ?? <String>[]) {
      _measurements.putIfAbsent(k, () => TextEditingController());
    }
    return OrderDraft(
      fabricOptions: _fabricOptions,
      currency: _currency,
      id: _draftId,
      updatedAt: DateTime.now(),
      customerId: _customerId,
      garmentId: _garmentId,
      step: _step,
      dueDate: _dueDate,
      priceCents: parseMoney(_price.text),
      depositCents: parseMoney(_deposit.text) ?? 0,
      notes: _notes.text,
      measurements: {
        for (final key in _garment?.requiredMeasurements ?? <String>[])
          if (double.tryParse(_measurements[key]!.text.trim())
              case final double value)
            key: value / (_cm ? 2.54 : 1),
      },
    );
  }

  void _showError(Object error) => setState(
    () => _error = error is BusinessException
        ? error.message
        : 'The operation could not be completed. Please try again.',
  );
  void _next() {
    setState(() => _error = null);
    if (_step == 0 && _customerId == null) {
      _showError(const BusinessException('Choose a customer to continue.'));
      return;
    }
    if (_step == 1 && _garmentId == null) {
      _showError(const BusinessException('Choose a garment to continue.'));
      return;
    }
    if (_step == 2 && !_form.currentState!.validate()) return;
    if (_step < 3) {
      setState(() {
        _step++;
        _dirty = true;
      });
    }
  }

  Future<bool> _saveDraft() async {
    if (_busy) return false;
    if ((_price.text.trim().isNotEmpty && parseMoney(_price.text) == null) ||
        parseMoney(_deposit.text) == null) {
      _showError(
        const BusinessException(
          'Use a valid amount with no more than two decimal places before saving.',
        ),
      );
      return false;
    }
    for (final key in _garment?.requiredMeasurements ?? <String>[]) {
      final text = _measurements[key]!.text.trim();
      final value = double.tryParse(text);
      if (text.isNotEmpty &&
          (value == null ||
              !value.isFinite ||
              value < 0 ||
              (value == 0 &&
                  !RegExp(
                    r'(^|_)(sleeveLength|frontNeck|backNeck)$',
                  ).hasMatch(key)) ||
              value > (_cm ? 1016 : 400))) {
        _showError(
          BusinessException(
            'Enter a valid ${_garment!.label(key).toLowerCase()} measurement before saving the draft.',
          ),
        );
        return false;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await StudioScope.of(context).saveDraft(_draft());
      if (!mounted) return false;
      setState(() => _dirty = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Draft saved. Resume it from Orders.')),
        ),
      );
      return true;
    } catch (error) {
      if (mounted) _showError(error);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _close() async {
    if (_busy) return;
    if (_dirty) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.tr('Keep your work?')),
          content: Text(
            context.tr(
              'Save a draft to continue later, or discard your unsaved changes.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'stay'),
              child: Text(context.tr('Keep editing')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'discard'),
              child: Text(context.tr('Discard changes')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, 'save'),
              child: Text(context.tr('Save draft')),
            ),
          ],
        ),
      );
      if (choice == null || choice == 'stay') return;
      if (choice == 'save' && !await _saveDraft()) return;
    }
    if (!mounted) return;
    setState(() {
      _allowPop = true;
      _dirty = false;
    });
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/orders');
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final repository = StudioScope.of(context);
    try {
      validateOrderDraft(_draft(), repository);
    } catch (error) {
      _showError(error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final order = await repository.createOrder(_draft());
      if (!mounted) return;
      setState(() {
        _dirty = false;
        _allowPop = true;
      });
      context.go('/orders/${order.id}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('{id} created successfully.', {'id': order.id}),
          ),
        ),
      );
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addCustomer() async {
    final customer = await showCustomerForm(context);
    if (customer != null && mounted) {
      setState(() {
        _customerId = customer.id;
        _dirty = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    for (final k in _garment?.requiredMeasurements ?? <String>[]) {
      _measurements.putIfAbsent(k, () => TextEditingController());
    }
    final repository = StudioScope.of(context);
    const steps = ['Customer', 'Garment', 'Measurements', 'Review'];
    final stepName = context.tr(steps[_step]);
    return PopScope(
      canPop: (!_dirty || _allowPop) && !_busy,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: _step == 0
                ? context.tr('Back to orders')
                : context.tr('Previous step'),
            onPressed: _busy
                ? null
                : () {
                    if (_step == 0) {
                      _close();
                    } else {
                      setState(() {
                        _step--;
                        _error = null;
                      });
                    }
                  },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            context.tr('New order'),
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: _busy ? null : _saveDraft,
              child: Text(context.tr('Save draft')),
            ),
            IconButton(
              tooltip: context.tr('Close order'),
              onPressed: _busy ? null : _close,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            if (repository.isDemo) const _DemoNotice(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('STEP {step} OF 4 · {name}', {
                          'step': '${_step + 1}',
                          'name': context.isIndicLocale
                              ? stepName
                              : stepName.toUpperCase(),
                        }),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: (_step + 1) / 4,
                        minHeight: 3,
                        color: CramaColors.primary,
                        backgroundColor: CramaColors.outlineVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Text(
                                context.tr(_error!),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          if (_step == 0)
                            ChooseCustomerStep(
                              customers: repository.customers,
                              selectedId: _customerId,
                              onAddCustomer: _addCustomer,
                              onSelected: (id) => setState(() {
                                if (_customerId != id) {
                                  for (final controller
                                      in _measurements.values) {
                                    controller.clear();
                                  }
                                }
                                _customerId = id;
                                _dirty = true;
                              }),
                            )
                          else if (_step == 1)
                            SelectGarmentStep(
                              catalog: repository.garments,
                              selectedId: _garmentId,
                              onSelected: (id) => setState(() {
                                _garmentId = id;
                                _fabricOptions =
                                    _garment!.recipe == 'unsupported'
                                    ? null
                                    : fabricDefaultsFor(_garment!);
                                for (final k
                                    in _garment!.requiredMeasurements) {
                                  _measurements.putIfAbsent(
                                    k,
                                    () => TextEditingController(),
                                  );
                                }
                                _price.text =
                                    _garment!.priceCents > 0 &&
                                        _currency ==
                                            (_garment!.currency ?? 'USD')
                                    ? (_garment!.priceCents / 100)
                                          .toStringAsFixed(2)
                                    : '';
                                _dirty = true;
                              }),
                            )
                          else if (_step == 2 && _garment != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CaptureMeasurementsStep(
                                  garment: _garment!,
                                  controllers: _measurements,
                                  centimetres: _cm,
                                  onUnitChanged: (v) => setState(() {
                                    for (final c in _measurements.values) {
                                      final n = double.tryParse(c.text);
                                      if (n != null) {
                                        c.text = (n * (v ? 2.54 : 1 / 2.54))
                                            .toStringAsFixed(3);
                                      }
                                    }
                                    _cm = v;
                                  }),
                                  onChanged: _changed,
                                  onLoadPrevious:
                                      repository
                                              .customer(_customerId!)
                                              ?.measurements
                                              .isNotEmpty ==
                                          true
                                      ? () => setState(() {
                                          final previous = repository
                                              .customer(_customerId!)!
                                              .measurements;
                                          for (final key
                                              in _garment!
                                                  .requiredMeasurements) {
                                            _measurements[key]!.text =
                                                previous[key] == null
                                                ? ''
                                                : (previous[key]! *
                                                          (_cm ? 2.54 : 1))
                                                      .toString();
                                          }
                                          _dirty = true;
                                        })
                                      : null,
                                ),
                                if (_fabricOptions != null)
                                  FabricPlanner(
                                    key: ValueKey('order-fabric-$_garmentId'),
                                    garment: _garment!,
                                    catalog: repository.garments,
                                    measurements: _draft().measurements,
                                    options: _fabricOptions!,
                                    onChanged: (v) => setState(() {
                                      _fabricOptions = v;
                                      _dirty = true;
                                    }),
                                  ),
                              ],
                            )
                          else
                            _review(repository),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: CramaColors.surface,
              border: Border(
                top: BorderSide(color: CramaColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_step + 1} / 4 · $stepName',
                    style: const TextStyle(
                      fontSize: 12,
                      color: CramaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  key: const Key('order-continue'),
                  onPressed: _busy
                      ? null
                      : _step == 3
                      ? _submit
                      : _next,
                  child: Text(
                    _busy
                        ? context.tr('Saving…')
                        : _step == 3
                        ? context.tr('Create order')
                        : context.tr('Continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _review(BusinessRepository repository) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      EditorialHeader(
        eyebrow: context.tr('The final details'),
        title: context.tr('Ready for the workroom.'),
        subtitle: context.tr(
          'Review the commission, quote and delivery date before creating the order.',
        ),
      ),
      const SizedBox(height: 24),
      CramaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              repository.customer(_customerId ?? '')?.name ??
                  context.tr('Customer not selected'),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            Text(_garment?.name ?? context.tr('Garment not selected')),
            if (_garment?.requiredMeasurements.isNotEmpty == true) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 18,
                runSpacing: 10,
                children: [
                  for (final key in _garment!.requiredMeasurements)
                    Text(
                      '${_garment!.label(key).split(' · ').map(context.tr).join(' · ')}: ${_measurements[key]!.text} in',
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
      TextFormField(
        key: const Key('order-price'),
        controller: _price,
        onChanged: (_) => _changed(),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: context.tr('Quoted price ({currency})', {
            'currency': _currency,
          }),
          prefixText: '$_currency ',
        ),
        validator: (value) =>
            parseMoney(value ?? '') == null || parseMoney(value ?? '')! <= 0
            ? context.tr(
                'Enter a positive price with up to two decimal places.',
              )
            : null,
      ),
      const SizedBox(height: 20),
      TextFormField(
        key: const Key('order-deposit'),
        controller: _deposit,
        onChanged: (_) => _changed(),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: context.tr('Deposit received ({currency})', {
            'currency': _currency,
          }),
          prefixText: '$_currency ',
        ),
        validator: (value) {
          final amount = parseMoney(value ?? '');
          return amount == null || amount > (parseMoney(_price.text) ?? 0)
              ? context.tr('Enter a deposit between zero and the quoted price.')
              : null;
        },
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () async {
          final now = DateTime.now();
          final first = DateTime(now.year, now.month, now.day);
          final date = await showDatePicker(
            context: context,
            initialDate: _dueDate.isBefore(first) ? first : _dueDate,
            firstDate: first,
            lastDate: first.add(const Duration(days: 3650)),
          );
          if (date != null && mounted) {
            setState(() {
              _dueDate = date;
              _dirty = true;
            });
          }
        },
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        label: Text(
          context.tr('Delivery · {date}', {'date': formatDate(_dueDate)}),
        ),
      ),
      const SizedBox(height: 20),
      TextFormField(
        controller: _notes,
        onChanged: (_) => _changed(),
        maxLines: 4,
        maxLength: 2000,
        decoration: InputDecoration(
          labelText: context.tr('Atelier notes (optional)'),
          alignLabelWithHint: true,
        ),
      ),
    ],
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: CramaColors.secondaryContainer,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
    child: Text(
      context.tr(
        'Demo workspace · Changes last for this session only. Backend connection is being set up.',
      ),
      style: const TextStyle(
        fontSize: 11,
        color: CramaColors.onSecondaryContainer,
      ),
    ),
  );
}
