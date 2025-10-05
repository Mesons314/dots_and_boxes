import 'package:flutter/material.dart';
import 'dart:math';
import 'game_logic.dart';

class BoardPainter extends CustomPainter {
  final GameState state;
  final bool showCoords;
  BoardPainter({required this.state, this.showCoords = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paintDot = Paint()..color = Colors.black;
    final paintLine = Paint()..strokeWidth = 6..strokeCap = StrokeCap.round;
    final padding = size.width * 0.08;
    final available = size.width - padding * 2;
    final cell = available / (state.nDots - 1);

    for (int r = 0; r < state.nDots; r++) {
      for (int c = 0; c < state.nDots - 1; c++) {
        final x1 = padding + c * cell;
        final y1 = padding + r * cell;
        final x2 = padding + (c + 1) * cell;
        final y2 = y1;
        paintLine.color = state.h[r][c] ? Colors.blue : Colors.grey.shade300;
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paintLine);
      }
    }
    for (int r = 0; r < state.nDots - 1; r++) {
      for (int c = 0; c < state.nDots; c++) {
        final x1 = padding + c * cell;
        final y1 = padding + r * cell;
        final x2 = x1;
        final y2 = padding + (r + 1) * cell;
        paintLine.color = state.v[r][c] ? Colors.blue : Colors.grey.shade300;
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paintLine);
      }
    }

    final boxPaint = Paint()..style = PaintingStyle.fill;
    for (int r = 0; r < state.nDots - 1; r++) {
      for (int c = 0; c < state.nDots - 1; c++) {
        final owner = state.boxes[r][c];
        if (owner != Player.none) {
          final left = padding + c * cell;
          final top = padding + r * cell;
          final rect = Rect.fromLTWH(left + 8, top + 8, cell - 16, cell - 16);
          boxPaint.color = owner == Player.human ? Colors.green.withOpacity(0.4) : Colors.red.withOpacity(0.4);
          canvas.drawRect(rect, boxPaint);
        }
      }
    }

    for (int r = 0; r < state.nDots; r++) {
      for (int c = 0; c < state.nDots; c++) {
        final x = padding + c * cell;
        final y = padding + r * cell;
        canvas.drawCircle(Offset(x, y), 6, paintDot);
      }
    }

    if (showCoords) {
      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      for (int r = 0; r < state.nDots; r++) {
        for (int c = 0; c < state.nDots; c++) {
          textPainter.text = TextSpan(text: '($r,$c)', style: TextStyle(fontSize: 10, color: Colors.black));
          textPainter.layout();
          final x = padding + c * cell;
          final y = padding + r * cell;
          textPainter.paint(canvas, Offset(x + 8, y + 8));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PainterUtils {
  static EdgeMove? hitTestEdge(Offset tap, double size, int nDots) {
    final padding = size * 0.08;
    final available = size - padding * 2;
    final cell = available / (nDots - 1);
    final threshold = cell * 0.28;

    for (int r = 0; r < nDots; r++) {
      for (int c = 0; c < nDots - 1; c++) {
        final x1 = padding + c * cell;
        final y1 = padding + r * cell;
        final x2 = padding + (c + 1) * cell;
        final y2 = y1;
        final center = Offset((x1 + x2) / 2, y1);
        if ((tap - center).distance <= threshold) return EdgeMove(true, r, c);
      }
    }
    for (int r = 0; r < nDots - 1; r++) {
      for (int c = 0; c < nDots; c++) {
        final x1 = padding + c * cell;
        final y1 = padding + r * cell;
        final x2 = x1;
        final y2 = padding + (r + 1) * cell;
        final center = Offset(x1, (y1 + y2) / 2);
        if ((tap - center).distance <= threshold) return EdgeMove(false, r, c);
      }
    }
    return null;
  }
}
