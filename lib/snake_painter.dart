import 'dart:math';
import 'package:flutter/material.dart';

class SnakePainter extends CustomPainter {
  final List<Point<int>> snake;
  final Point<int> food;
  final int rows;
  final int cols;
  final double squareSize;

  SnakePainter({
    required this.snake,
    required this.food,
    required this.rows,
    required this.cols,
    required this.squareSize,
  });

  @override
  
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()..color = Colors.black87;
    canvas.drawRect(Offset.zero & size, paintBg);

    // draw boundary
    final boundaryPaint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(Offset.zero & size, boundaryPaint);

    // draw snake
    final snakePaint = Paint()..color = Colors.greenAccent;
    for (var i = 0; i < snake.length; i++) {
      final p = snake[i];
      final r = Rect.fromLTWH(p.x * squareSize, p.y * squareSize, squareSize, squareSize);
      canvas.drawRect(r.deflate(1.0), snakePaint);
    }

    // draw food
    final foodPaint = Paint()..color = Colors.redAccent;
    final fx = food.x * squareSize + squareSize / 2;
    final fy = food.y * squareSize + squareSize / 2;
    canvas.drawCircle(Offset(fx, fy), squareSize * 0.4, foodPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
