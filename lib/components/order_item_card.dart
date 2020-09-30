import 'package:flutter/material.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'dish_thumbnail_box.dart';

class OrderItemCard extends StatelessWidget {
  const OrderItemCard({
    @required this.dish,
    @required this.count,
    @required this.price,
  });

  final DishModel dish;
  final String count;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          DishThumbnailBox(
              imagePath: dish.images.length > 0 ? dish.images[0] : null,
              isVeg: true,
              isNonVeg: false),
          SizedBox(width: 10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(
                  dish.productName,
                  overflow: TextOverflow.ellipsis,
                  style: kOrderItemTitleStyle,
                ),
              ),
              Text(
                'Supply Starts: ${dish.dishSupplyStartDateTime}',
                style: TextStyle(fontSize: 10.0),
              ),
              Text(
                'Supply Ends: ${dish.dishSupplyCloseDateTime}',
                style: TextStyle(fontSize: 10.0),
              ),
              SizedBox(height: 5.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Qty: $count',
                    style: kOrderItemSubtextStyle,
                  ),
                  Padding(
                    padding:
                        EdgeInsets.only(bottom: 4.0, left: 5.0, right: 5.0),
                    child: Icon(Icons.adjust, size: 5.0),
                  ),
                  Text(
                    'Rs.$price',
                    style: kOrderItemSubtextStyle,
                  )
                ],
              )
            ],
          ),
          SizedBox(width: 5.0),
        ],
      ),
    );
  }
}
