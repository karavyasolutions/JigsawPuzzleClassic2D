import 'package:material_ui/material_ui.dart';

/// Draws the tile grid of a swap puzzle over a picture preview.
class GridLinesPainter extends CustomPainter {
  GridLinesPainter({required this.cols, required this.rows});

  final int cols;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var c = 1; c < cols; c++) {
      final x = size.width * c / cols;
      path
        ..moveTo(x, 0)
        ..lineTo(x, size.height);
    }
    for (var r = 1; r < rows; r++) {
      final y = size.height * r / rows;
      path
        ..moveTo(0, y)
        ..lineTo(size.width, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.black.withValues(alpha: 0.25),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant GridLinesPainter old) => old.cols != cols || old.rows != rows;
}
