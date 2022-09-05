
import 'package:flutter/material.dart';
import 'package:stringr/stringr.dart';

import '../../../../components/dish_thumbnail_box.dart';
import '../../../../components/order_time_left_text.dart';
import '../../../../components/small_chip.dart';
import '../../../../models/dish_model.dart';

class MenuItemCard extends StatelessWidget {
  const MenuItemCard({super.key,
    required this.onPressed,
    required this.onDelete,
    required this.onUpdate,
    required this.onPublishToggle,
    required this.dish,
  });

  final DishModel dish;
  final Function onPressed;
  final Function onDelete;
  final Function onUpdate;
  final Function(bool value) onPublishToggle;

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
    return SizedBox(
      width: pWidth * 0.9,
      child: Row(
        children: [
          InkWell(
            onTap: () => onPressed(),
            child: DishThumbnailBox(
              imagePath: dish.images.isNotEmpty ? dish.images[0] : '',
              isVeg: dish.foodType == 'veg',
              isNonVeg: dish.foodType == 'non-veg',
            ),
          ),
          const SizedBox(width: 10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => onPressed(),
                child: SizedBox(
                  width: pWidth * 0.68,
                  child: Text(
                    dish.productName.camelCase(),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: pWidth * 0.040,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5.0),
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
                  const SizedBox(width: 5.0),
                  SmallChip(
                    label: 'Qty: ${dish.servingCount}',
                    color: dish.servingArea == 'local'
                        ? Colors.cyan
                        : Colors.purple,
                  ),
                  const SizedBox(width: 5.0),
                  SmallChip(
                    label:
                        dish.publishStatus == 'Published' ? 'LIVE' : 'InActive',
                    color: dish.publishStatus == 'Published'
                        ? Colors.green
                        : Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              (_isSold() == false)
                  ? OrderTimeLeftText(dish: dish)
                  : const Text(
                      'Sold Out',
                      style: TextStyle(fontSize: 10.0, color: Colors.grey),
                    ),
              SizedBox(
                width: pWidth * 0.68,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 20.0,
                      child: Switch(
                        activeColor:
                            Theme.of(context).appBarTheme.backgroundColor,
                        value: dish.publishStatus == 'Published' ? true : false,
                        onChanged: onPublishToggle,
                      ),
                    ),
                    Row(
                      children: [
                        if (dish.totalQuantitySold < 1)
                          InkWell(
                            onTap: () => onUpdate(),
                            child: const Icon(
                              Icons.border_color,
                              size: 17.0,
                            ),
                          ),
                        const SizedBox(width: 20.0),
                        if (dish.totalQuantitySold < 1)
                          InkWell(
                            onTap: () => onDelete(),
                            child: Icon(
                              Icons.delete,
                              color: theme.primaryColor,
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
