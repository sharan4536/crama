import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Offset the animation phase for each dot
            final double offset = index * 0.2;
            final double t = (_controller.value + offset) % 1.0;
            
            // Create a bouncing curve
            final double y = -10 * (t < 0.5 ? (0.25 - (t - 0.5) * (t - 0.5)) : 0.0);
            
            return Transform.translate(
              offset: Offset(0, y),
              child: child,
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: CramaColors.tertiary,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}
