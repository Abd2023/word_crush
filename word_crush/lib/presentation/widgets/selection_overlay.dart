import 'package:flutter/material.dart';
import 'package:word_crush/domain/models/position.dart';

class LineSelectionOverlay extends StatelessWidget {
  final List<Position> selection;
  final double cellSize;

  const LineSelectionOverlay({super.key, required this.selection, required this.cellSize});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _SelectionPainter(selection, cellSize, Theme.of(context).colorScheme.primary),
    );
  }
}

class _SelectionPainter extends CustomPainter {
  final List<Position> path;
  final double cellSize;
  final Color color;

  _SelectionPainter(this.path, this.cellSize, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (path.isEmpty) return;

    final paint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = cellSize * 0.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final points = path.map((p) => Offset(p.col * cellSize + cellSize / 2, p.row * cellSize + cellSize / 2)).toList();

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i+1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SelectionPainter oldDelegate) {
    return oldDelegate.path != path || oldDelegate.cellSize != cellSize;
  }
}
