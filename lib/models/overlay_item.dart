import 'package:flutter/material.dart';

enum OverlayType { text, image, signature }

class OverlayItem {
  OverlayType type;

  Offset position;
  double scale;

  dynamic data; // text string / Uint8List image bytes

  Color textColor;
  double fontSize;

  OverlayItem({
    required this.type,
    required this.position,
    this.scale = 1.0,
    this.data,
    this.textColor = Colors.black,
    this.fontSize = 18,
  });
}
