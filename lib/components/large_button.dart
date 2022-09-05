import 'package:flutter/material.dart';

class LargeButton extends StatelessWidget {
  const LargeButton({
    super.key,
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
      child: TextButton(
        onPressed: () => onPressed(),
        style: ButtonStyle(
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          backgroundColor:
              MaterialStateProperty.all(color ?? theme.primaryColor),
        ),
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
