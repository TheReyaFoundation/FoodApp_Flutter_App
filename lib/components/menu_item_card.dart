import 'dart:io';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:strings/strings.dart';

import 'dish_thumbnail_box.dart';

class MenuItemCard extends StatelessWidget {
  MenuItemCard({
    @required this.onPressed,
    @required this.onDelete,
    @required this.onUpdate,
    @required this.onPublishToggle,
    @required this.dish,
  });

  final DishModel dish;
  final Function onPressed;
  final Function onDelete;
  final Function onUpdate;
  final Function(bool value) onPublishToggle;

  bool _isClosed() {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(dish.orderCloseDateTime);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  bool _isSold() {
    int totalQty = dish.servingCount;
    int orderSold = dish.totalQuantitySold;
    if ((totalQty - orderSold) <= 0) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Container(
      width: pWidth * 0.9,
      child: Row(
        children: [
          InkWell(
            onTap: onPressed,
            child: DishThumbnailBox(
              imagePath: dish.images.length > 0 ? dish.images[0] : null,
              isVeg: dish.foodType == 'veg',
              isNonVeg: dish.foodType == 'non-veg',
            ),
          ),
          SizedBox(width: 10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onPressed,
                child: Container(
                  width: pWidth * 0.68,
                  child: Text(
                    camelize(dish.productName) ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Calibre',
                      fontSize: pWidth * 0.040,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 5.0),
              Row(
                children: [
                  SmallChip(
                    label: dish.servingArea == 'local'
                        ? 'My Clients'
                        : 'All Users',
                    color: dish.servingArea == 'local'
                        ? Colors.cyan
                        : Colors.purple,
                  ),
                  SizedBox(width: 5.0),
                  SmallChip(
                    label: 'Qty: ${dish.servingCount}',
                    color: dish.servingArea == 'local'
                        ? Colors.cyan
                        : Colors.purple,
                  ),
                  SizedBox(width: 5.0),
                  SmallChip(
                    label:
                        dish.publishStatus == 'Published' ? 'LIVE' : 'InActive',
                    color: dish.publishStatus == 'Published'
                        ? Colors.green
                        : Colors.red,
                  ),
                ],
              ),
              SizedBox(height: 10.0),
              (_isSold() == false)
                  ? OrderTimeLeftText(dish: dish)
                  : Text(
                      'Sold Out',
                      style: TextStyle(fontSize: 10.0, color: Colors.grey),
                    ),
              Container(
                width: pWidth * 0.68,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 20.0,
                      child: Switch(
                        value: dish.publishStatus == 'Published' ? true : false,
                        onChanged: onPublishToggle,
                      ),
                    ),
                    Row(
                      children: [
                        if (dish != null && dish.totalQuantitySold < 1)
                          InkWell(
                            onTap: onUpdate,
                            child: Icon(
                              Icons.border_color,
                              size: 17.0,
                            ),
                          ),
                        SizedBox(width: 20.0),
                        if (dish != null && dish.totalQuantitySold < 1)
                          InkWell(
                            onTap: onDelete,
                            child: Icon(
                              Icons.delete,
                              color: kPrimaryColor,
                            ),
                          ),
                      ],
                    )
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
