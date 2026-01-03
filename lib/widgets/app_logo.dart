import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double? height;
  
  const AppLogo({
    super.key,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback if logo is not found
        return const SizedBox.shrink();
      },
    );
  }
}
