import 'package:flutter/material.dart';
import 'file:///C:/Users/Jay/AndroidStudioProjects/fac_food_app/lib/screens/chef/orders_screen/components/menu_item_details.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:strings/strings.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ChefGlobalOrdersPage extends StatelessWidget {
  final List<DishModel> dishList;
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  final Function onPullDown;

  ChefGlobalOrdersPage({Key key, this.dishList, this.onPullDown});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      onRefresh: () {
        onPullDown();
        _refreshController.refreshCompleted();
      },
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 10.0),
            dishList.length > 0
                ? Column(
                    children: List.generate(dishList.length, (index) {
                      if (dishList[index].servingArea == 'global') {
                        return MenuItemDetails(
                          dish: dishList[index],
                          title: camelize(dishList[index].productName),
                          totalQty: '${dishList[index].servingCount} Servings',
                          orderPlaced:
                              '${dishList[index].totalQuantitySold}/${dishList[index].servingCount} Servings',
                          pickedUp:
                              '${dishList[index].pickedQuantity}/${dishList[index].totalQuantitySold} Items',
                          orderCloseTime:
                              '${dishList[index].orderCloseDateTime}',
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
                            size: screenSize.width * 0.2,
                          ),
                          Text(
                            'No Orders Yet',
                            style: theme.textTheme.bodyText2,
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
      ),
    );
  }
}
