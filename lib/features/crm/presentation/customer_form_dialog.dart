import 'package:flutter/material.dart';
import '../../../core/data/business_models.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';

Future<Customer?> showCustomerForm(BuildContext context) =>
    showDialog<Customer>(
      context: context,
      builder: (_) => _CustomerForm(repository: StudioScope.of(context)),
    );

class _CustomerForm extends StatefulWidget {
  final BusinessRepository repository;
  const _CustomerForm({required this.repository});
  @override
  State<_CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<_CustomerForm> {
  final _form = GlobalKey<FormState>();
  final _operationId = newRequestId();
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _email = TextEditingController();
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final customer = await widget.repository.createCustomer(
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        operationId: _operationId,
      );
      if (mounted) Navigator.of(context).pop(customer);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is BusinessException
              ? error.message
              : 'Customer could not be saved. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(context.tr('New customer')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('customer-name'),
                  controller: _name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: context.tr('Full name'),
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? context.tr('Enter at least two characters.')
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.tr('Phone (optional)'),
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: context.tr('Email (optional)'),
                  ),
                  validator: (value) =>
                      value!.trim().isNotEmpty &&
                          !RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(value.trim())
                      ? context.tr('Enter a valid email address.')
                      : null,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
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
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(
            _saving ? context.tr('Saving…') : context.tr('Save customer'),
          ),
        ),
      ],
    ),
  );
}
