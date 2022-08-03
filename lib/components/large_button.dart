import 'package:flutter/material.dart';

class LargeButton extends StatelessWidget {
  const LargeButton({
    required this.text,
    this.icon,
    this.color,
    required this.onPressed,
  });

  final String text;
  final Icon? icon;
  final Color? color;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      height: 55.0,
      width: pWidth * 0.6,
      child: FlatButton(
        onPressed: () => onPressed(),
        color: color ?? theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
