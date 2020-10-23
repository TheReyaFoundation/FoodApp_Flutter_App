import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefLocalOrdersPage extends StatelessWidget {
  ChefLocalOrdersPage({@required this.dishList});
  final List<DishModel> dishList;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),

          dishList.length > 0
              ? Column(
                  children: List.generate(dishList.length, (index) {
                    if (dishList[index].servingArea == 'local') {
                      return MenuItemDetails(
                        title: dishList[index].productName,
                        totalQty: '${dishList[index].servingCount} ' +
                            'Servings'.tr(),
                        orderPlaced: '0/${dishList[index].servingCount} ' +
                            'Servings'.tr(),
                        pickedUp: '0/0 ' + 'Items'.tr(),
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

          // MenuItemDetails(
          //   title: 'Chicken Masala',
          //   totalQty: '50 Servings',
          //   orderPlaced: '30/50 Servings',
          //   pickedUp: '20/30 Items',
          //   orderCloseTime: '5 hrs 20 mins',
          // ),
          // MenuItemDetails(
          //   title: 'Goan Fish Thali',
          //   totalQty: '50 Servings',
          //   orderPlaced: '30/50 Servings',
          //   pickedUp: '20/30 Items',
          //   orderCloseTime: '5 hrs 20 mins',
          // ),
        ],
      ),
    );
  }
}
