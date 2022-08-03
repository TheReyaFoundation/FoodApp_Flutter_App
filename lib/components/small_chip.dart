import 'package:flutter/material.dart';

class SmallChip extends StatelessWidget {
  const SmallChip({
    Key? key,
    required this.label,
    required this.color,
  }) : super(key: key);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      height: screenSize.width * 0.03,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.0)),
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Text(
            label,
            style: TextStyle(
                fontSize: screenSize.width * 0.02, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
