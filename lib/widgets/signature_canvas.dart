import 'dart:ui';
import 'package:flutter/material.dart';

class SignatureCanvas extends StatefulWidget {
  const SignatureCanvas({super.key});

  @override
  State<SignatureCanvas> createState() => _SignatureCanvasState();
}

class _SignatureCanvasState extends State<SignatureCanvas> {
  List<Offset> points = [];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          points.add(details.localPosition);
        });
      },
      onPanEnd: (_) {
        points.add(Offset.zero);
      },
      child: CustomPaint(painter: _SigPainter(points), size: Size.infinite),
    );
  }
}

class _SigPainter extends CustomPainter {
  final List<Offset> points;

  _SigPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 3
      ..color = Colors.black
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => true;
}
