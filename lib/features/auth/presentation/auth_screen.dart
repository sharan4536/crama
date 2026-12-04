import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';
import 'package:crama/shared/widgets/crama_button.dart';
import 'package:crama/shared/widgets/crama_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if the screen is wide enough for the side-by-side layout
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: CramaColors.background,
      body: Stack(
        children: [
          // Slow pan radial gradient background
          _buildAnimatedBackground(),

          SafeArea(
            child: isDesktop
                ? _buildDesktopLayout(context)
                : _buildMobileLayout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        // Creates a slow moving background effect
        final xOffset = (0.5 - _bgController.value) * 2;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(xOffset, -1.0),
              radius: 2.0,
              colors: const [
                Color(0xFF0D1C2D), // surface-container-low
                CramaColors.background,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        // Left Side: Hero Brand Area
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(48.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.diamond_outlined, // Crama Logo Placeholder
                  size: 64,
                  color: CramaColors.onSurface,
                ),
                const SizedBox(height: 48),
                Text(
                  'Step into the future',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    foreground: Paint()
                      ..shader =
                          const LinearGradient(
                            colors: [
                              Colors.white,
                              CramaColors.primary,
                              CramaColors.surfaceVariant,
                            ],
                          ).createShader(
                            const Rect.fromLTWH(0.0, 0.0, 300.0, 70.0),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 1,
                      color: CramaColors.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'BOUTIQUE INTELLIGENCE',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: CramaColors.onSurfaceVariant,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
                // Note: The massive 3D illustration would normally be loaded here
                // via Image.asset or network, with an aurora glow behind it.
                // We'll leave space for it to match the HTML layout intent.
              ],
            ),
          ),
        ),

        // Right Side: Login Card
        Expanded(
          flex: 4,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _buildLoginCard(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Icon(
              Icons.diamond_outlined,
              size: 48,
              color: CramaColors.onSurface,
            ),
            const SizedBox(height: 32),

            // Title
            Text(
              'Step into the future',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'BOUTIQUE INTELLIGENCE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CramaColors.onSurfaceVariant,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 48),

            // Login Card
            _buildLoginCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0B).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.05),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 48,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Welcome Back',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Authenticate to access your workspace',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CramaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Custom Text Field for Phone Number
              const CramaTextField(
                label: 'Phone Number',
                hintText: 'Enter your phone number',
                prefixIcon: Icons.phone_iphone_rounded,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),

              CramaButton(
                label: 'Continue',
                onPressed: () {},
                icon: Icons.arrow_forward_rounded,
              ),

              const SizedBox(height: 32),

              // Divider
              Row(
                children: [
                  Expanded(
                    child: Divider(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'OR CONTINUE WITH',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CramaColors.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Social Buttons
              Row(
                children: [
                  Expanded(
                    child: CramaButton(
                      label: 'Google',
                      type: CramaButtonType.secondary,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CramaButton(
                      label: 'Apple',
                      type: CramaButtonType.secondary,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Trust Badges
              Container(
                padding: const EdgeInsets.only(top: 24),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTrustBadge(Icons.check_circle_outline, 'Secure'),
                    const SizedBox(width: 16),
                    _buildTrustBadge(Icons.cloud_done_outlined, 'Cloud Sync'),
                    const SizedBox(width: 16),
                    _buildTrustBadge(Icons.psychology_outlined, 'AI Powered'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: CramaColors.tertiary),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CramaColors.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
