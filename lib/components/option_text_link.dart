import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class OptionTextLink extends StatelessWidget {
  OptionTextLink({@required this.text, @required this.onPressed});

  final String text;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Text(
              text ?? '',
              style: theme.textTheme.headline3,
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.only(bottom: 2.0),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 12.0,
                color: Colors.black87,
              ),
            )
          ],
        ),
      ),
    );
  }
}
