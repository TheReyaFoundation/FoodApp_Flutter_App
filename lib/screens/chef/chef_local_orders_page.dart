import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';

class ChefLocalOrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),
          MenuItemDetails(
            title: 'Special Gajar Ka Halwa',
            totalQty: '50 Servings',
            orderPlaced: '30/50 Servings',
            pickedUp: '20/30 Items',
            orderCloseTime: '5 hrs 20 mins',
          ),
          MenuItemDetails(
            title: 'Chicken Masala',
            totalQty: '50 Servings',
            orderPlaced: '30/50 Servings',
            pickedUp: '20/30 Items',
            orderCloseTime: '5 hrs 20 mins',
          ),
          MenuItemDetails(
            title: 'Goan Fish Thali',
            totalQty: '50 Servings',
            orderPlaced: '30/50 Servings',
            pickedUp: '20/30 Items',
            orderCloseTime: '5 hrs 20 mins',
          ),
        ],
      ),
    );
  }
}
