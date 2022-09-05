import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class BigButton extends StatelessWidget {
  const BigButton(
      {Key? key,
      required this.pWidth,
      required this.text,
      required this.onPress})
      : super(key: key);

  final double pWidth;
  final String text;
  final Function onPress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: pWidth,
      margin: EdgeInsets.symmetric(horizontal: pWidth * 0.18),
      child: TextButton(
        style: ButtonStyle(
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          backgroundColor: MaterialStateProperty.all(kButtonColor),
        ),
        onPressed: () => onPress(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
