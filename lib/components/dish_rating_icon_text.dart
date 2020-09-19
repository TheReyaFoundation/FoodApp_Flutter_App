import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class DishRatingIconText extends StatelessWidget {
  const DishRatingIconText({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.star,
          color: kRatingIconColor,
        ),
        SizedBox(width: 5.0),
        Text(
          '3.5',
          style: kBoldTextStyle,
        )
      ],
    );
  }
}
