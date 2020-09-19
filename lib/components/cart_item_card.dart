import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/customer_dish_detail_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'dish_rating_icon_text.dart';
import 'large_dish_thumbnail_box.dart';
import 'order_count_button.dart';
import 'order_time_left_text.dart';

class CustomerCartItemCard extends StatelessWidget {
  const CustomerCartItemCard({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => CustomerDishDetailScreen(),
        //   ),
        // );
      },
      child: Row(
        children: [
          LargeDishThumbnailBox(
            isVeg: true,
          ),
          SizedBox(width: 15.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delicieux',
                style: kDishTitleTextStyle,
              ),
              Text(
                'Chef Satvik Khare',
                style: kSecondaryLabelStyle,
              ),
              OrderTimeLeftText(),
              Text(
                '₹ 200/per serving',
                style: kSecondaryLabelStyle,
              ),
            ],
          ),
          Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DishRatingIconText(),
              SizedBox(height: 10.0),
              OrderCountButton(),
            ],
          )
        ],
      ),
    );
  }
}
