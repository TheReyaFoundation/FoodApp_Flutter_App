import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';
import 'package:foodapp_master/utilities/constants.dart';

class ChefGlobalOrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),
          Center(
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
          )
          // MenuItemDetails(
          //   title: 'Chicken Biryani',
          //   totalQty: '50 Servings',
          //   orderPlaced: '30/50 Servings',
          //   pickedUp: '20/30 Items',
          //   orderCloseTime: '5 hrs 20 mins',
          // ),
          // MenuItemDetails(
          //   title: 'Paneer Butter Masala',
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
