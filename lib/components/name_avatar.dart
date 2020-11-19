import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class NameAvatar extends StatelessWidget {
  const NameAvatar({Key key, @required this.name, @required this.color})
      : super(key: key);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: color,
      child: Text(
        name[0].toUpperCase(),
        style: TextStyle(
            fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
