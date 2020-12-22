import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class RoleSelectButton extends StatelessWidget {
  final String imagePath;
  final String label;
  final Function onPress;

  RoleSelectButton({this.imagePath, this.label, this.onPress});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: Container(
        child: Column(
          children: <Widget>[
            Image.asset(
              imagePath,
              height: 170.0,
            ),
            Text(
              label,
              style: TextStyle(
                  fontFamily: 'Calibre', fontSize: 20.0, color: kButtonColor),
            ),
          ],
        ),
      ),
    );
  }
}