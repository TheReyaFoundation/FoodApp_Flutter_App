import 'package:flutter/material.dart';

class ColorCard extends StatelessWidget {
  const ColorCard({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.circular(9.0)),
      child: child,
    );
  }
}
