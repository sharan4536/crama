import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crama/core/theme/crama_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _auroraController;
  late AnimationController _glowController;
  late AnimationController _shimmerController;
  late AnimationController _wakeUpController;
  late AnimationController _loadingController;

  @override
  void initState() {
    super.initState();

    // Aurora wave animation
    _auroraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    // Pulse glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Text shimmer animation
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Wake up animation for entrance
    _wakeUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // Loading bar animation
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _auroraController.dispose();
    _glowController.dispose();
    _shimmerController.dispose();
    _wakeUpController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CramaColors.auroraBase,
      body: Stack(
        children: [
          // Background Aurora Shader Effect (Simulated)
          _buildAuroraBackground(),

          // Overlay gradient for readability
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CramaColors.background.withValues(alpha: 0.4),
                  Colors.transparent,
                  CramaColors.background.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    // Glassmorphic Stage
                    _buildGlassPanel(),

                    const Spacer(),

                    // Loading Indicator
                    _buildLoadingIndicator(),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuroraBackground() {
    return AnimatedBuilder(
      animation: _auroraController,
      builder: (context, child) {
        final value = _auroraController.value;
        return Stack(
          children: [
            Positioned(
              top: -100 + (value * 50),
              left: -100 - (value * 30),
              child: _buildBlurOrb(CramaColors.auroraWave1, 300),
            ),
            Positioned(
              bottom: -50 - (value * 40),
              right: -50 + (value * 60),
              child: _buildBlurOrb(CramaColors.auroraWave2, 250),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBlurOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.6),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.6),
            blurRadius: 100,
            spreadRadius: 50,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassPanel() {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _wakeUpController,
              curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
            ),
          ),
      child: FadeTransition(
        opacity: _wakeUpController,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0B).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 48,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Logo with glow
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Subtle glow
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) {
                          return Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: CramaColors.tertiary.withValues(
                                    alpha: 0.1 + (_glowController.value * 0.1),
                                  ),
                                  blurRadius: 64,
                                  spreadRadius: 20,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      // Logo placeholder (Use actual asset in prod)
                      Icon(
                        Icons
                            .diamond_outlined, // Placeholder for actual CRAMA logo
                        size: 100,
                        color: CramaColors.onSurface,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Shimmering Text
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      return ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.8),
                              CramaColors.tertiary,
                              Colors.white.withValues(alpha: 0.8),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                            transform: GradientRotation(
                              _shimmerController.value * 2 * 3.14159,
                            ),
                          ).createShader(bounds);
                        },
                        child: Text(
                          'CRAMA',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(color: Colors.white),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Subtitle
                  Text(
                    'AI POWERED BOUTIQUE OPERATING SYSTEM',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: CramaColors.onSurfaceVariant,
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.w500,
                      fontSize: 12, // Adjusted for proper uppercase display
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _wakeUpController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
      child: Column(
        children: [
          Text(
            'INITIALIZING CORE SYSTEMS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.onSurfaceVariant.withValues(alpha: 0.6),
              letterSpacing: 2.4,
            ),
          ),
          const SizedBox(height: 16),
          // Custom Loading Bar
          Container(
            width: 240,
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
            clipBehavior: Clip.hardEdge,
            child: AnimatedBuilder(
              animation: _loadingController,
              builder: (context, child) {
                return Stack(
                  children: [
                    Positioned(
                      left: -72 + (_loadingController.value * 312), // 240 + 72
                      child: Container(
                        width: 72,
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              CramaColors.tertiary,
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: CramaColors.tertiary.withValues(
                                alpha: 0.5,
                              ),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
