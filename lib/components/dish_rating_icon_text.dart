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
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width/7,
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star,
              size: 14,
              color: Colors.white,
            ),
            SizedBox(width: 3,),
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Text(
                rating ?? "0.0",
                style: TextStyle(
                  color: Colors.white
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
