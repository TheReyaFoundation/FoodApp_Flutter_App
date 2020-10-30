import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:strings/strings.dart';

class ChefGlobalOrdersPage extends StatelessWidget {
  final List<DishModel> dishList;

  const ChefGlobalOrdersPage({Key key, this.dishList}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),
          dishList.length > 0
              ? Column(
                  children: List.generate(dishList.length, (index) {
                    if (dishList[index].servingArea == 'global') {
                      return MenuItemDetails(
                        title: camelize(dishList[index].productName),
                        totalQty: '${dishList[index].servingCount} Servings',
                        orderPlaced:
                            '${dishList[index].totalQuantitySold}/${dishList[index].servingCount} Servings',
                        pickedUp:
                            '${dishList[index].pickedQuantity}/${dishList[index].totalQuantitySold} Items',
                        orderCloseTime: '${dishList[index].orderCloseDateTime}',
                      );
                    } else {
                      return SizedBox();
                    }
                  }),
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 50.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          color: Colors.black12,
                          size: 100.0,
                        ),
                        Text(
                          'No Orders Yet',
                          style: kSecondaryLabelStyle,
                        )
                      ],
                    ),
                  ),
                ),
          SizedBox(
            height: 300.0,
          )
        ],
      ),
    );
  }
}
