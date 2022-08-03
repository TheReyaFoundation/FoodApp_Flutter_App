import 'package:flutter/material.dart';

class ColorCard extends StatelessWidget {
  const ColorCard({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.circular(9.0)),
        child: child,
      ),
    );
  }
}
