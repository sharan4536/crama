import 'package:flutter/material.dart';
import 'core/theme/crama_theme.dart';
import 'core/routing/app_router.dart';
import 'core/data/business_repository.dart';
import 'core/data/firebase_auth_api.dart';
import 'features/auth/presentation/backend_gate.dart';

void main() {
  const demoMode = bool.fromEnvironment('CRAMA_DEMO_MODE');
  runApp(
    !demoMode && BackendConfig.environment.isConfigured
        ? const BackendGate(config: BackendConfig.environment)
        : const CramaApp(),
  );
}

class CramaApp extends StatelessWidget {
  final BusinessRepository? repository;
  const CramaApp({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return StudioScope(
      repository: repository ?? previewRepository,
      child: MaterialApp.router(
        title: 'CRAMA',
        debugShowCheckedModeBanner: false,
        theme: CramaTheme.editorialTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
