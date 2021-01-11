import 'dart:io';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:strings/strings.dart';

import '../../../../components/dish_thumbnail_box.dart';

class MenuItemCard extends StatelessWidget {
  MenuItemCard({
    @required this.onPressed,
    @required this.onDelete,
    @required this.onUpdate,
    // @required this.onPublishToggle,
    @required this.dish,
  });

  final DishModel dish;
  final Function onPressed;
  final Function onDelete;
  final Function onUpdate;
  // final Function(bool value) onPublishToggle;

  //checks if item is sold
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
    final theme = Theme.of(context);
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: onPressed,
                  child: Container(
                    // width: pWidth * 0.68,
                    child: Text(
                      camelize(dish.productName) ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: pWidth * 0.05,
                        // fontWeight: FontWeight.w400,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),

                Text(
                  "Weight ( in gm ) ${dish.dishWeight}" ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: pWidth * 0.04,
                    // fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  "${dish.servingCount} in stock" ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: pWidth * 0.04,
                    // fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),

                SizedBox(height: 8.0),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // if (dish != null && dish.totalQuantitySold < 1)
                    // FlatButton.icon(
                    //   onPressed: onUpdate,
                    //   label: Text("Edit",
                    //     style: TextStyle(
                    //       color: Colors.green
                    //     ),
                    //   ),
                    //   icon: Icon(Icons.border_color,color: Colors.green),
                    // ),

                    // Spacer()

                    // if (dish != null && dish.totalQuantitySold < 1)
                    // FlatButton.icon(
                    //   onPressed: onDelete,
                    //   label: Text("Remove",
                    //     style: TextStyle(
                    //         color: Colors.red
                    //     ),
                    //   ),
                    //   icon: Icon(Icons.delete,color: Colors.red),
                    // ),

                    if (dish != null && dish.totalQuantitySold < 1)
                      InkWell(
                        onTap: onUpdate,
                        child: Row(
                          children: [
                            Icon(Icons.border_color,color: Colors.green),
                            Text("Edit",
                              style: TextStyle(
                                  color: Colors.green
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (dish != null && dish.totalQuantitySold < 1)
                      InkWell(
                        onTap: onDelete,
                        child: Row(
                          children: [
                            Icon(Icons.delete,color: Colors.red),
                            Text("Remove",
                              style: TextStyle(
                                  color: Colors.red
                              ),
                            ),
                          ],
                        ),
                      ),
                    // SizedBox(width: 20.0),
                    //
                    //   InkWell(
                    //     onTap: onDelete,
                    //     child: Icon(
                    //       Icons.delete,
                    //       color: theme.primaryColor,
                    //     ),
                    //   ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
