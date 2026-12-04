import 'package:flutter/material.dart';
import 'core/theme/crama_theme.dart';
import 'core/routing/app_router.dart';

void main() {
  runApp(const CramaApp());
}

class CramaApp extends StatelessWidget {
  const CramaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CRAMA',
      debugShowCheckedModeBanner: false,
      theme: CramaTheme.darkTheme, // CRAMA is primarily Dark Mode
      routerConfig: appRouter,
    );
  }
}

