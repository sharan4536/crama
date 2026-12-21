import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/firebase_auth_api.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';

class AuthScreen extends StatefulWidget {
  final FirebaseAuthApi? auth;
  const AuthScreen({super.key, this.auth});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController();
  bool _createAccount = false, _busy = false;
  String? _error;
  String? _resetMessage;
  int _resetSeconds = 0;
  Timer? _resetTimer;
  @override
  void dispose() {
    _resetTimer?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({bool reset = false}) async {
    if (_busy || (reset && _resetSeconds > 0)) return;
    if (widget.auth == null) {
      setState(
        () => _error =
            'Firebase sign-in is being configured. The current preview uses demo data.',
      );
      return;
    }
    if (reset) {
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) {
        setState(() => _error = 'Enter your email address first.');
        return;
      }
    } else if (!_form.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      if (reset) _resetMessage = null;
    });
    try {
      if (reset) {
        await widget.auth!.resetPassword(_email.text);
        if (mounted) {
          setState(() {
            _resetMessage =
                'If an account exists for this email, a reset link has been sent. Check your inbox and spam folder.';
            _resetSeconds = 60;
          });
          _resetTimer?.cancel();
          _resetTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
            if (!mounted) {
              timer.cancel();
              return;
            }
            setState(() => _resetSeconds--);
            if (_resetSeconds == 0) timer.cancel();
          });
        }
      } else if (_createAccount) {
        await widget.auth!.signUp(_email.text, _password.text);
      } else {
        await widget.auth!.signIn(_email.text, _password.text);
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'The connection could not be completed. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                const SizedBox(
                  width: 110,
                  height: 160,
                  child: AtelierIllustration(),
                ),
                const SizedBox(height: 24),
                CramaCard(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EditorialHeader(
                          eyebrow: 'A place for your craft',
                          title: _createAccount
                              ? 'Make room for your craft.'
                              : 'Welcome to your studio.',
                          subtitle: _createAccount
                              ? 'Create an account to open a shared workspace.'
                              : 'Sign in to access your studio across devices.',
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                          ),
                          validator: (value) =>
                              RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              ).hasMatch(value?.trim() ?? '')
                              ? null
                              : 'Enter a valid email address.',
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _password,
                          obscureText: true,
                          autofillHints: [
                            _createAccount
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                          onFieldSubmitted: (_) => _busy ? null : _submit(),
                          validator: (value) => (value?.length ?? 0) < 6
                              ? 'Use at least six characters.'
                              : null,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _busy || _resetSeconds > 0
                                ? null
                                : () => _submit(reset: true),
                            child: Text(
                              _resetSeconds > 0
                                  ? 'Resend in ${_resetSeconds}s'
                                  : 'Forgot password?',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        if (_resetMessage != null)
                          Semantics(
                            liveRegion: true,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: CramaColors.primary.withValues(
                                  alpha: 0.07,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.mark_email_read_outlined,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Reset email sent',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _resetMessage!,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: CramaColors.primary,
                              ),
                            ),
                          ),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: Text(
                            _busy
                                ? 'Connecting…'
                                : _createAccount
                                ? 'Create account'
                                : 'Enter your studio',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  _createAccount = !_createAccount;
                                  _error = null;
                                }),
                          child: Text(
                            _createAccount
                                ? 'Already have an account? Sign in'
                                : 'New here? Create an account',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
