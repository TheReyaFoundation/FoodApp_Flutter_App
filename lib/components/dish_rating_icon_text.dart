import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class DishRatingIconText extends StatelessWidget {
  final String rating;
  const DishRatingIconText(
    this.rating
  ) ;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.star,
          color: kRatingIconColor,
        ),
        SizedBox(width: 5.0),
        Text(
          rating ?? "0.0",
          style: theme.textTheme.headline2,
        )
      ],
    );
  }
}
