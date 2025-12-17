import 'package:flutter/material.dart';
import 'detector.dart';

class OverlayPainter extends CustomPainter {
  final List<Detection> detections;
  OverlayPainter(this.detections);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (var d in detections) {
      canvas.drawRect(d.box, paint);
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${d.label} ${(d.score * 100).toStringAsFixed(1)}%',
          style: const TextStyle(color: Colors.green, fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, d.box.topLeft);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}