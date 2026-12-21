import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/data/business_repository.dart';
import 'core/data/firebase_auth_api.dart';
import 'core/l10n/locale_controller.dart';
import 'core/routing/app_router.dart';
import 'core/theme/crama_theme.dart';
import 'features/auth/presentation/backend_gate.dart';

void main() {
  const demoMode = bool.fromEnvironment('CRAMA_DEMO_MODE');
  runApp(
    !demoMode && BackendConfig.environment.isConfigured
        ? const BackendGate(config: BackendConfig.environment)
        : const CramaApp(),
  );
}

class CramaApp extends StatefulWidget {
  final BusinessRepository? repository;
  final LocaleController? localeController;
  const CramaApp({super.key, this.repository, this.localeController});

  @override
  State<CramaApp> createState() => _CramaAppState();
}

class _CramaAppState extends State<CramaApp> {
  LocaleController? _ownedController;

  LocaleController get _controller =>
      widget.localeController ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.localeController == null) {
      _ownedController = LocaleController(store: SecureLocaleStore());
      unawaited(_ownedController!.load());
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => CramaLocale(
      controller: _controller,
      child: StudioScope(
        repository: widget.repository ?? previewRepository,
        child: MaterialApp.router(
          title: 'CRAMA',
          debugShowCheckedModeBanner: false,
          locale: _controller.locale,
          supportedLocales: CramaLanguage.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: CramaTheme.themeFor(_controller.locale),
          routerConfig: appRouter,
        ),
      ),
    ),
  );
}
