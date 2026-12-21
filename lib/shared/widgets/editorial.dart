import 'package:flutter/material.dart';
import '../../core/l10n/crama_l10n.dart';
import '../../core/theme/crama_colors.dart';
import '../../core/theme/crama_typography.dart';

class EditorialHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? action;
  const EditorialHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.action,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.isIndicLocale ? eyebrow : eyebrow.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CramaColors.primary,
              letterSpacing: context.isIndicLocale ? 0 : 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: constraints.maxWidth < 600 ? 36 : 46,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              color: CramaColors.onSurfaceVariant,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      );
      if (constraints.maxWidth < 650 || action == null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading,
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: heading),
          const SizedBox(width: 24),
          action!,
        ],
      );
    },
  );
}

class EditorialSectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const EditorialSectionTitle(this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.displaySmall),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class EditorialBadge extends StatelessWidget {
  final String label;
  final Color color;
  const EditorialBadge(
    this.label, {
    super.key,
    this.color = CramaColors.tertiary,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: context.isIndicLocale ? 0 : 0.4,
      ),
    ),
  );
}

class InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color color;
  const InitialsAvatar(
    this.initials, {
    super.key,
    this.size = 42,
    this.color = CramaColors.primary,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(size / 2),
    ),
    child: Text(
      initials,
      style: TextStyle(
        fontFamily: CramaTypography.editorial,
        fontSize: size * .4,
        color: color,
      ),
    ),
  );
}

/// A locally drawn dress form keeps the studio motif crisp at every resolution.
class AtelierIllustration extends StatelessWidget {
  const AtelierIllustration({super.key});
  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _AtelierPainter());
}

class _AtelierPainter extends CustomPainter {
  const _AtelierPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * .03);
    final scale = size.height / 290;
    canvas.scale(scale);
    final fill = Paint()..color = CramaColors.primary.withValues(alpha: .07);
    final line = Paint()
      ..color = CramaColors.primary.withValues(alpha: .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawOval(
      const Rect.fromLTWH(-105, 0, 210, 270),
      Paint()..color = CramaColors.surface.withValues(alpha: .45),
    );
    final dress = Path()
      ..moveTo(-12, 35)
      ..lineTo(-14, 50)
      ..cubicTo(-32, 51, -44, 60, -49, 74)
      ..lineTo(-33, 83)
      ..cubicTo(-35, 104, -26, 115, -24, 129)
      ..cubicTo(-27, 154, -51, 183, -67, 213)
      ..quadraticBezierTo(0, 237, 67, 213)
      ..cubicTo(51, 183, 27, 154, 24, 129)
      ..cubicTo(26, 115, 35, 104, 33, 83)
      ..lineTo(49, 74)
      ..cubicTo(44, 60, 32, 51, 14, 50)
      ..lineTo(12, 35)
      ..close();
    canvas.drawPath(dress, fill);
    canvas.drawPath(dress, line);
    canvas.drawOval(const Rect.fromLTWH(-12, 31, 24, 8), line);
    canvas.drawLine(const Offset(0, 40), const Offset(0, 226), line);
    canvas.drawPath(
      Path()
        ..moveTo(-33, 83)
        ..quadraticBezierTo(0, 103, 33, 83)
        ..moveTo(-24, 129)
        ..quadraticBezierTo(0, 138, 24, 129)
        ..moveTo(-15, 136)
        ..quadraticBezierTo(-15, 181, -30, 222)
        ..moveTo(15, 136)
        ..quadraticBezierTo(15, 181, 30, 222),
      line,
    );
    canvas.drawLine(const Offset(0, 229), const Offset(0, 265), line);
    canvas.drawLine(const Offset(-30, 267), const Offset(30, 267), line);
    canvas.drawLine(const Offset(-78, 112), const Offset(-78, 205), line);
    for (var i = 0; i < 10; i++) {
      canvas.drawLine(
        Offset(-78, 112 + i * 10),
        Offset(i.isEven ? -70 : -74, 112 + i * 10),
        line,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AtelierPainter oldDelegate) => false;
}
