import 'package:flutter/material.dart';

/// Custom icon widget showing two overlapping documents
/// Matches the provided icon design with two overlapping rectangular shapes
class DocumentsIcon extends StatelessWidget {
  final double? size;
  final Color? color;

  const DocumentsIcon({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? IconTheme.of(context).color ?? Colors.black87;
    final iconSize = size ?? 24.0;

    return CustomPaint(
      size: Size(iconSize, iconSize),
      painter: _DocumentsIconPainter(color: iconColor),
    );
  }
}

class _DocumentsIconPainter extends CustomPainter {
  final Color color;

  _DocumentsIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Back document (bottom, left) - slightly larger
    final backRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.18,
        size.width * 0.72,
        size.height * 0.72,
      ),
      const Radius.circular(2),
    );
    // Fill back document
    canvas.drawRRect(backRect, fillPaint);
    // Stroke back document
    canvas.drawRRect(backRect, paint);

    // Front document (top, right, overlapping) - slightly smaller and offset
    final frontRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.22,
        size.height * 0.10,
        size.width * 0.72,
        size.height * 0.72,
      ),
      const Radius.circular(2),
    );
    // Fill front document
    canvas.drawRRect(frontRect, fillPaint);
    // Stroke front document
    canvas.drawRRect(frontRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
