import 'package:flutter/material.dart';

class SmallChip extends StatelessWidget {
  const SmallChip({
    Key key,
    @required this.label,
    @required this.color,
  }) : super(key: key);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.0),
      height: 10.0,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.0)),
      child: Align(
        alignment: Alignment.center,
        child: Text(
          label ?? '',
          style: TextStyle(fontSize: 8.0, color: Colors.white),
        ),
      ),
    );
  }
}
