import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/app_bar_white.dart';
import 'package:foodapp_master/components/dish_thumbnail_box.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/order_item_card.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/chef/chef_global_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_local_orders_page.dart';

import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/order.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/order_data.dart';
import 'package:provider/provider.dart';

import 'order_pickup_screen.dart';

class ChefOrdersPage extends StatefulWidget {
  @override
  _ChefOrdersPageState createState() => _ChefOrdersPageState();
}

class _ChefOrdersPageState extends State<ChefOrdersPage> {
  String orderId;
  List<Map> orderPickupList = [];
  bool _loading = false;
  String _message;
  DateTime dateTime = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    final pHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppBarWhite(
              icon: Icons.insert_chart,
              title: 'Order Details',
              rightIcon: Icons.calendar_today,
              rightText:
                  '${dateTime.day} - ${dateTime.month} - ${dateTime.year}',
            ),
            LocalGlobalTogglePage(
              pageOne: ChefLocalOrdersPage(),
              pageTwo: ChefGlobalOrdersPage(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
          backgroundColor: kPrimaryColor,
          child: Icon(Icons.search),
          onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => OrderPickupScreen()));
          }),
    );
  }
}

// class MyFloatingActionButton extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return FloatingActionButton(
//       onPressed: () {
//         showBottomSheet(
//             context: context,
//             builder: (context) => Container(
//               color: Colors.red,
//             ));
//       },
//     );
//   }
// }
