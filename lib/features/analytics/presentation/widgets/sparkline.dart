import 'package:flutter/material.dart';
import '../../../../core/theme/crama_colors.dart';

class SparklineWidget extends StatelessWidget {
  final Color color;
  final List<double> dataPoints;

  const SparklineWidget({
    super.key,
    required this.color,
    required this.dataPoints,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(color: color, dataPoints: dataPoints),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;
  final List<double> dataPoints;

  _SparklinePainter({required this.color, required this.dataPoints});

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final double max = dataPoints.reduce((a, b) => a > b ? a : b);
    final double min = dataPoints.reduce((a, b) => a < b ? a : b);
    final double range = max - min == 0 ? 1 : max - min;

    final double stepX = size.width / (dataPoints.length - 1);
    
    final Path path = Path();
    final Path fillPath = Path();
    
    // Start at bottom left for fill
    fillPath.moveTo(0, size.height);

    for (int i = 0; i < dataPoints.length; i++) {
      final double x = i * stepX;
      // Invert Y so higher values are higher up
      final double y = size.height - (((dataPoints[i] - min) / range) * size.height);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    // Complete fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw Fill
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(0.2),
          color.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));
    
    canvas.drawPath(fillPath, fillPaint);

    // Draw Line
    final Paint linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
