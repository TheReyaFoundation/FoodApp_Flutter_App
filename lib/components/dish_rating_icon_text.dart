import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class DishRatingIconText extends StatelessWidget {
  const DishRatingIconText({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const Icon(
          Icons.star,
          color: kRatingIconColor,
        ),
        const SizedBox(width: 5.0),
        Text(
          '3.5',
          style: theme.textTheme.headline2,
        )
      ],
    );
  }
}
