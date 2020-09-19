import 'package:flutter/material.dart';
import 'package:foodapp_master/components/menu_item_details.dart';

class ChefGlobalOrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),
          MenuItemDetails(
            title: 'Chicken Biryani',
            totalQty: '50 Servings',
            orderPlaced: '30/50 Servings',
            pickedUp: '20/30 Items',
            orderCloseTime: '5 hrs 20 mins',
          ),
          MenuItemDetails(
            title: 'Paneer Butter Masala',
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
