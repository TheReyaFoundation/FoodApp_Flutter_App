import 'package:flutter/material.dart';

class SmallButton extends StatelessWidget {
  const SmallButton({required this.text, required this.onPressed});

  final String text;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FlatButton(
      padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 10.0),
      onPressed: () => onPressed(),
      color: theme.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: Text(
        text,
      ),
    );
  }
}
