import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/app_bar_white.dart';
import 'package:foodapp_master/components/dish_thumbnail_box.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/order_item_card.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/components/top-app-bar.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/chef/chef_global_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_local_orders_page.dart';

import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/order.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/order_data.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  List<DishModel> _dishList = [];

  @override
  void initState() {
    _fetchDishes();
    super.initState();
  }

  void _fetchDishes() async {
    print('fetching dishes');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    setState(() => _loading = true);
    List<DishModel> dishes = await Dish().dishList(userId: userId);
    if (dishes != null) {
      if (dishes.length > 0) {
        setState(() {
          _dishList = dishes;
          _loading = false;
        });
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        setState(() => _loading = false);
      }
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            TopAppBar(
              title: 'Orders',
              icon: Icons.insert_chart,
              color: kPrimaryColor,
            ),
            LocalGlobalTogglePage(
              pageOne: ChefLocalOrdersPage(
                dishList: _dishList,
              ),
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
