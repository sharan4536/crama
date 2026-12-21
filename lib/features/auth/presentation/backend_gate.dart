import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/firebase_auth_api.dart';
import '../../../core/data/firebase_business_repository.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/crama_theme.dart';
import '../../../main.dart';
import 'auth_screen.dart';
import '../../../shared/widgets/operation_form.dart';

class BackendGate extends StatefulWidget {
  final BackendConfig config;
  final SessionStore? sessionStore;
  final FirebaseAuthApi? auth;
  const BackendGate({
    super.key,
    required this.config,
    this.sessionStore,
    this.auth,
  });
  @override
  State<BackendGate> createState() => _BackendGateState();
}

class _BackendGateState extends State<BackendGate> with WidgetsBindingObserver {
  late FirebaseAuthApi _auth;
  late bool _ownsAuth;
  FirebaseBusinessRepository? _repository;
  String? _error, _restoreError, _user;
  bool _verified = false, _busy = false, _restoring = true;
  int _generation = 0;
  List<Map<String, dynamic>> _workspaces = [];
  final _studioName = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsAuth = widget.auth == null;
    _auth =
        (widget.auth ??
              FirebaseAuthApi(
                widget.config,
                sessionStore: widget.sessionStore ?? SecureSessionStore(),
              ))
          ..addListener(_onAuth);
    if (_auth.signedIn) {
      _restoring = false;
      _onAuth();
    } else {
      unawaited(_restoreSession());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _generation++;
    _auth.removeListener(_onAuth);
    _repository?.dispose();
    if (_ownsAuth) _auth.dispose();
    _studioName.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    final generation = _generation;
    if (mounted) {
      setState(() {
        _restoring = true;
        _restoreError = null;
      });
    }
    try {
      await _auth.restoreSession();
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(
          () => _restoreError = error is BusinessException
              ? error.message
              : 'Could not verify your saved session. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _restoring = false);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _repository?.setForeground(state == AppLifecycleState.resumed);
  }

  void _onAuth() {
    if (_user == _auth.userId && _verified == _auth.emailVerified) return;
    _generation++;
    _repository?.dispose();
    setState(() {
      _repository = null;
      _user = _auth.userId;
      _verified = _auth.emailVerified;
      _error = null;
      _restoreError = null;
      _workspaces = [];
      _busy = false;
      if (_auth.signedIn) _restoring = false;
    });
    if (_auth.signedIn && _auth.emailVerified) _loadWorkspaces();
  }

  Future<void> _loadWorkspaces({bool forceChoose = false}) async {
    final generation = _generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    final client = FirebaseApiClient(_auth);
    try {
      final result = await client.request('GET', 'workspaces') as Map;
      if (!mounted || generation != _generation) return;
      final values = (result['workspaces'] as List)
          .map((value) => Map<String, dynamic>.from(value as Map))
          .toList();
      Map<String, dynamic>? autoOpen;
      if (values.length == 1 && !forceChoose) {
        autoOpen = values.first;
      } else if (values.length > 1 && !forceChoose && _auth.userId != null) {
        final preferredId = await _auth.sessionStore.readLastWorkspaceId(
          _auth.userId!,
        );
        if (preferredId != null) {
          for (final w in values) {
            if (w['id'] == preferredId) {
              autoOpen = w;
              break;
            }
          }
        }
      }
      if (autoOpen != null) {
        await _open(autoOpen, generation);
      } else {
        setState(() => _workspaces = values);
      }
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'The studio could not be loaded. Check your connection and try again.',
        );
      }
    } finally {
      client.close();
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  Future<void> _open(Map<String, dynamic> workspace, int generation) async {
    final repository = FirebaseBusinessRepository(
      api: FirebaseApiClient(_auth),
      workspaceId: workspace['id'] as String,
      workspaceName: workspace['name'] as String,
      chooseWorkspace: _chooseWorkspace,
    );
    repository.setForeground(
      WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    try {
      await repository.start();
      if (!mounted || generation != _generation) {
        repository.dispose();
        return;
      }
      repository.setForeground(
        WidgetsBinding.instance.lifecycleState == null ||
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
      );
      if (_auth.userId != null) {
        unawaited(
          _auth.sessionStore.writeLastWorkspaceId(
            _auth.userId!,
            workspace['id'] as String,
          ),
        );
      }
      appRouter.go('/dashboard');
      setState(() => _repository = repository);
    } catch (_) {
      repository.dispose();
      rethrow;
    }
  }

  void _chooseWorkspace() {
    final old = _repository;
    setState(() => _repository = null);
    old?.dispose();
    _loadWorkspaces(forceChoose: true);
  }

  Future<void> _joinStudio(BuildContext dialogContext) async {
    final client = FirebaseApiClient(_auth);
    try {
      final saved = await showOperationForm(
        dialogContext,
        title: 'Join invited studio',
        fields: const [
          OperationField(
            'code',
            'Invitation code',
            required: true,
            maxLength: 200,
          ),
        ],
        save: (values) async {
          await client.request('POST', 'workspaces/join', body: values);
        },
      );
      if (saved == true && mounted) await _loadWorkspaces(forceChoose: true);
    } finally {
      client.close();
    }
  }

  Future<void> _createStudio() async {
    if (_studioName.text.trim().isEmpty) {
      setState(() => _error = 'Enter your studio name.');
      return;
    }
    final generation = _generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    final client = FirebaseApiClient(_auth);
    try {
      final result =
          await client.request(
                'POST',
                'workspaces',
                body: {'name': _studioName.text.trim()},
              )
              as Map;
      await _open(Map<String, dynamic>.from(result), generation);
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'The studio could not be created. Please try again.',
        );
      }
    } finally {
      client.close();
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  Future<void> _verify(bool send) async {
    final generation = _generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (send) {
        await _auth.sendVerification();
        if (mounted) {
          setState(() => _error = 'Verification email sent. Check your inbox.');
        }
      } else {
        await _auth.token(forceRefresh: true);
        await _auth.reloadProfile();
        if (mounted && !_auth.emailVerified) {
          setState(
            () => _error =
                'Your email is not verified yet. Open the link in your inbox, then try again.',
          );
        }
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'This request could not be completed. Please try again.',
        );
      }
    } finally {
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_repository != null) return CramaApp(repository: _repository);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CramaTheme.editorialTheme,
      home: _restoring
          ? const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Restoring your studio session…'),
                  ],
                ),
              ),
            )
          : _restoreError != null && !_auth.signedIn
          ? Scaffold(
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Reconnect your studio.',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(_restoreError!),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _restoreSession,
                          child: const Text('Try again'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () {
                            _auth.signOut();
                            setState(() => _restoreError = null);
                          },
                          child: const Text('Sign in with another account'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : !_auth.signedIn
          ? AuthScreen(auth: _auth)
          : Scaffold(
              appBar: AppBar(
                actions: [
                  TextButton(
                    onPressed: _auth.signOut,
                    child: const Text('Sign out'),
                  ),
                ],
              ),
              body: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          !_auth.emailVerified
                              ? 'A studio of your own.'
                              : _workspaces.isEmpty
                              ? 'Name your studio.'
                              : 'Choose your studio.',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 18),
                        if (!_auth.emailVerified) ...[
                          Text(
                            'Verify ${_auth.email ?? 'your email address'} to open your workspace.',
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _busy ? null : () => _verify(true),
                            child: const Text('Send verification email'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _busy ? null : () => _verify(false),
                            child: const Text('I’ve verified my email'),
                          ),
                        ] else if (_workspaces.isEmpty &&
                            !_busy &&
                            _error == null) ...[
                          TextField(
                            controller: _studioName,
                            maxLength: 120,
                            decoration: const InputDecoration(
                              labelText: 'Studio name',
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _busy ? null : _createStudio,
                            child: const Text('Create workspace'),
                          ),
                        ] else if (_workspaces.isNotEmpty) ...[
                          for (final workspace in _workspaces)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        setState(() => _busy = true);
                                        try {
                                          await _open(workspace, _generation);
                                        } catch (_) {
                                          if (mounted) {
                                            setState(
                                              () => _error =
                                                  'The studio could not be loaded. Please try again.',
                                            );
                                          }
                                        } finally {
                                          if (mounted) {
                                            setState(() => _busy = false);
                                          }
                                        }
                                      },
                                child: Text(workspace['name'] as String),
                              ),
                            ),
                        ],
                        if (_busy)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (_auth.emailVerified && !_busy)
                          Builder(
                            builder: (buttonContext) => OutlinedButton(
                              onPressed: () => _joinStudio(buttonContext),
                              child: const Text('Join invited studio'),
                            ),
                          ),
                        if (_error != null) ...[
                          const SizedBox(height: 20),
                          Text(_error!, style: const TextStyle(fontSize: 13)),
                          if (_auth.emailVerified)
                            TextButton(
                              onPressed: _busy ? null : _loadWorkspaces,
                              child: const Text('Try again'),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
