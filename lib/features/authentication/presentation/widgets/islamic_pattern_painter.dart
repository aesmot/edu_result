
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints a repeating eight-pointed star lattice, used as a subtle
/// watermark behind the authentication header.
///
/// The pattern is drawn procedurally instead of loading an image so it stays
/// sharp on every screen density and needs no extra assets or packages.
class IslamicPatternPainter extends CustomPainter {
  const IslamicPatternPainter({
    required this.color,
    this.cellSize = _defaultCellSize,
    this.strokeWidth = _defaultStrokeWidth,
  });

  /// Stroke color. Use a low-opacity color to keep the pattern subtle.
  final Color color;

  /// Width and height of one repeating cell in logical pixels.
  final double cellSize;

  /// Line thickness of the star outline.
  final double strokeWidth;

  static const double _defaultCellSize = 56;
  static const double _defaultStrokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    // The star path is built once and reused for every cell.
    final star = _buildStar(cellSize / 2);
    final columns = (size.width / cellSize).ceil();
    final rows = (size.height / cellSize).ceil();

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        canvas
          ..save()
          ..translate((column + 0.5) * cellSize, (row + 0.5) * cellSize)
          ..drawPath(star, paint)
          ..restore();
      }
    }
  }

  /// Builds a star made of two overlapping squares, centered on the origin.
  ///
  /// Outer points lie on [outerRadius]. The concave points sit on the radius
  /// where the two square edges intersect, which keeps the star geometrically
  /// exact instead of using an arbitrary ratio.
  static Path _buildStar(double outerRadius) {
    final innerRadius =
        outerRadius * math.cos(math.pi / 4) / math.cos(math.pi / 8);
    final path = Path();

    for (var i = 0; i < 16; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + i * math.pi / 8;
      final point = Offset(
        radius * math.cos(angle),
        radius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    return path..close();
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
