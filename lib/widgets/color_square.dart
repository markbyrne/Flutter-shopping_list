import 'package:flutter/material.dart';

class ColorSquare extends StatelessWidget {
  final Color color;
  final double size;

  const ColorSquare({super.key, required this.color, size}) : size = size ?? 24.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5.0),
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.5)],
          begin: AlignmentGeometry.topLeft,
          end: AlignmentGeometry.bottomRight,
        ),
      ),
    );
  }
}
