import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class BigButton extends StatelessWidget {
  const BigButton(
      {Key key, @required this.pWidth, @required this.text, this.onPress})
      : super(key: key);

  final double pWidth;
  final String text;
  final Function onPress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: pWidth,
      margin: EdgeInsets.symmetric(horizontal: pWidth * 0.18),
      child: FlatButton(
        color: kButtonColor,
        onPressed: onPress,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
