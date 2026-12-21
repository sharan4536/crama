import 'package:flutter/material.dart';
import '../../core/data/business_repository.dart';
import '../../core/l10n/crama_l10n.dart';

class OperationField {
  final String name, label, value;
  final bool required, multiline, enabled;
  final bool date;
  final int maxLength;
  final Map<String, String>? choices;
  final String? Function(String)? validate;
  const OperationField(
    this.name,
    this.label, {
    this.value = '',
    this.required = false,
    this.multiline = false,
    this.enabled = true,
    this.date = false,
    this.maxLength = 120,
    this.choices,
    this.validate,
  });
}

Future<bool?> showOperationForm(
  BuildContext context, {
  required String title,
  required List<OperationField> fields,
  required Future<void> Function(Map<String, String>) save,
  String? help,
  String button = 'Save',
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _OperationForm(
    title: title,
    fields: fields,
    save: save,
    help: help,
    button: button,
  ),
);

class _OperationForm extends StatefulWidget {
  final String title, button;
  final String? help;
  final List<OperationField> fields;
  final Future<void> Function(Map<String, String>) save;
  const _OperationForm({
    required this.title,
    required this.fields,
    required this.save,
    required this.button,
    this.help,
  });
  @override
  State<_OperationForm> createState() => _OperationFormState();
}

class _OperationFormState extends State<_OperationForm> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _values;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _values = {
      for (final f in widget.fields)
        f.name: TextEditingController(text: f.value),
    };
  }

  @override
  void dispose() {
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.save({
        for (final entry in _values.entries) entry.key: entry.value.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error is BusinessException
              ? error.message
              : 'Could not save. Check your connection and try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(context.tr(widget.title)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.help != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(context.tr(widget.help!)),
                  ),
                for (final field in widget.fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: field.choices != null
                        ? DropdownButtonFormField<String>(
                            key: Key('operation-${field.name}'),
                            initialValue: field.value,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: context.tr(field.label),
                            ),
                            items: field.choices!.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(
                                      context.tr(e.value),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: _busy || !field.enabled
                                ? null
                                : (v) => _values[field.name]!.text = v ?? '',
                            validator: (v) {
                              if (field.required && (v == null || v.isEmpty)) {
                                return context.tr('Choose {field}.', {
                                  'field': context
                                      .tr(field.label)
                                      .toLowerCase(),
                                });
                              }
                              final err = field.validate?.call(v ?? '');
                              return err == null ? null : context.tr(err);
                            },
                          )
                        : TextFormField(
                            key: Key('operation-${field.name}'),
                            controller: _values[field.name],
                            enabled: !_busy && field.enabled,
                            maxLength: field.maxLength,
                            minLines: field.multiline ? 2 : 1,
                            maxLines: field.multiline ? 4 : 1,
                            decoration: InputDecoration(
                              labelText: context.tr(field.label),
                              counterText: '',
                              suffixIcon: !field.date
                                  ? null
                                  : IconButton(
                                      tooltip: context.tr('Choose date'),
                                      icon: const Icon(
                                        Icons.calendar_month_outlined,
                                      ),
                                      onPressed: _busy
                                          ? null
                                          : () async {
                                              final initial =
                                                  DateTime.tryParse(
                                                    _values[field.name]!.text,
                                                  ) ??
                                                  DateTime.now();
                                              final picked =
                                                  await showDatePicker(
                                                    context: context,
                                                    initialDate:
                                                        initial.isBefore(
                                                              DateTime(1900),
                                                            ) ||
                                                            initial.isAfter(
                                                              DateTime(2100),
                                                            )
                                                        ? DateTime.now()
                                                        : initial,
                                                    firstDate: DateTime(1900),
                                                    lastDate: DateTime(2100),
                                                  );
                                              if (picked != null) {
                                                _values[field.name]!.text =
                                                    '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                              }
                                            },
                                    ),
                            ),
                            validator: (v) {
                              if (field.required &&
                                  (v?.trim().isEmpty ?? true)) {
                                return context.tr('Enter {field}.', {
                                  'field': context
                                      .tr(field.label)
                                      .toLowerCase(),
                                });
                              }
                              final err = field.validate?.call(v?.trim() ?? '');
                              return err == null ? null : context.tr(err);
                            },
                          ),
                  ),
                if (_error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      context.tr(_error!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(
            _busy ? context.tr('Saving…') : context.tr(widget.button),
          ),
        ),
      ],
    ),
  );
}
