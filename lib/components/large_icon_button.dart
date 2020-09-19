import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class LargeIconButton extends StatelessWidget {
  LargeIconButton(
      {@required this.text, this.icon, this.onPressed, this.isIcon});

  final String text;
  final IconData icon;
  final bool isIcon;
  final Function onPressed;
  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Container(
      height: 55.0,
      width: pWidth * 0.6,
      child: FlatButton(
        onPressed: onPressed,
        color: kButtonColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10.0),
            Text(
              text ?? '',
              style: kButtonTextStyle,
            ),
          ],
        ),
      ),
    );
  }
}
