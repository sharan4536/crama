import 'package:flutter/material.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../core/theme/crama_typography.dart';
import '../../../shared/widgets/editorial.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 150,
                height: 190,
                child: AtelierIllustration(),
              ),
              const SizedBox(height: 32),
              const Text(
                'crama',
                style: TextStyle(
                  fontFamily: CramaTypography.editorial,
                  fontSize: 76,
                  height: 1,
                  letterSpacing: -3,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('THE BOUTIQUE WORKSPACE'),
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: context.isIndicLocale ? 0 : 3,
                  color: CramaColors.primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('More room for what you love.'),
                style: const TextStyle(
                  fontSize: 13,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),
              const SizedBox(
                width: 110,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: CramaColors.primary,
                  backgroundColor: CramaColors.primaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
