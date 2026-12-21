import 'package:flutter/material.dart';
import '../../../core/theme/crama_colors.dart';
import '../../../core/theme/crama_typography.dart';
import '../../../shared/widgets/editorial.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 150, height: 190, child: AtelierIllustration()),
              SizedBox(height: 32),
              Text(
                'crama',
                style: TextStyle(
                  fontFamily: CramaTypography.editorial,
                  fontSize: 76,
                  height: 1,
                  letterSpacing: -3,
                ),
              ),
              SizedBox(height: 18),
              Text(
                'THE BOUTIQUE WORKSPACE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 3,
                  color: CramaColors.primary,
                ),
              ),
              SizedBox(height: 28),
              Text(
                'More room for what you love.',
                style: TextStyle(
                  fontSize: 13,
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 40),
              SizedBox(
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
