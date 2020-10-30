import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:strings/strings.dart';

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
                        title: camelize(dishList[index].productName),
                        totalQty: '${dishList[index].servingCount} ' +
                            'Servings'.tr(),
                        orderPlaced:
                            '${dishList[index].totalQuantitySold}/${dishList[index].servingCount} ' +
                                'Servings'.tr(),
                        pickedUp:
                            '${dishList[index].pickedQuantity}/${dishList[index].totalQuantitySold} ' +
                                'Items'.tr(),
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
