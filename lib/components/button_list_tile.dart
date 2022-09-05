import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class ButtonListTile extends StatelessWidget {
  const ButtonListTile(
      {super.key,
      required this.onPressed,
      required this.icon,
      required this.text});

  final Function onPressed;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => onPressed(),
      leading: Container(
        padding: const EdgeInsets.all(3.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.0),
          color: kUploadBackgroundColor,
        ),
        child: Icon(
          icon,
          color: kChefPrimaryColor,
        ),
      ),
      title: Text(
        text,
        style: theme.textTheme.bodyText1,
      ),
    );
  }
}
