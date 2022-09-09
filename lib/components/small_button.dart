import 'package:flutter/material.dart';
import 'package:path/path.dart';

class SmallButton extends StatelessWidget {
  const SmallButton({super.key, required this.text, required this.onPressed});

  final String text;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () => onPressed(),
      style: ButtonStyle(
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(
            horizontal: 30.0,
            vertical: 10.0,
          ),
        ),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        backgroundColor: MaterialStateProperty.all(theme.primaryColor),
      ),
      child: Text(
        style: const TextStyle(color: Colors.white),
        text,
      ),
    );
  }
}
