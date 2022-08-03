import 'package:flutter/material.dart';

import '../../../utilities/constants.dart';

class RoleSelectButton extends StatelessWidget {
  final String imagePath;
  final String label;
  final Function onPress;

  const RoleSelectButton({required this.imagePath, required this.label, required this.onPress});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return InkWell(
      onTap: ()  => onPress(),
      child: Container(
        child: Column(
          children: <Widget>[
            Image.asset(
              imagePath,
              height: 170.0,
            ),
            Text(label,
                style: theme.textTheme.headline2!
                    .copyWith(color: kChefPrimaryColor)),
          ],
        ),
      ),
    );
  }
}
