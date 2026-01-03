import 'package:flutter/material.dart';

class WineColorCircle extends StatelessWidget {
  final String? colorHex;
  final String colorDescription;

  const WineColorCircle({
    super.key,
    this.colorHex,
    required this.colorDescription,
  });

  @override
  Widget build(BuildContext context) {
    Color circleColor;
    
    if (colorHex != null && colorHex!.isNotEmpty) {
      try {
        final hexCode = colorHex!.replaceAll('#', '');
        circleColor = Color(int.parse('FF$hexCode', radix: 16));
      } catch (e) {
        circleColor = _getDefaultColor();
      }
    } else {
      circleColor = _getDefaultColor();
    }

    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: circleColor,
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Color _getDefaultColor() {
    // Default wine color if hex is not available
    return const Color(0xFF8B2635);
  }
}
