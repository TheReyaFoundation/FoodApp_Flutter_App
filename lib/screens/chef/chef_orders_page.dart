import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/my_flutter_app_icons.dart';
import 'package:foodapp_master/components/pickup_icon.dart';

import 'package:foodapp_master/components/top-app-bar.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/chef/chef_global_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_local_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_order_screen_for_web.dart';

import 'package:foodapp_master/services/dish.dart';

import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';

import 'package:modal_progress_hud/modal_progress_hud.dart';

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

  String _calculateTimeLeft(timeLeft) {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    var supplyEndTime = format.parse(timeLeft);
    var timeRemaining = supplyEndTime.difference(timeNow).toString().split(':');
    String rHour = timeRemaining[0];
    String rMinute = timeRemaining[1];
    String formattedTimeLeft = '$rHour:$rMinute';
    return formattedTimeLeft;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Orders',
          style: kWhiteText,
        ),
        backgroundColor: kPrimaryColor,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 700) {
              return ChefOrderScreenForWeb();
            } else {
              return Column(
                children: [
                  // TopAppBar(
                  //   title: 'Orders',
                  //   icon: Icons.insert_chart,
                  //   color: kPrimaryColor,
                  // ),
                  LocalGlobalTogglePage(
                    pageOne: ChefLocalOrdersPage(
                      dishList: _dishList,
                    ),
                    pageTwo: ChefGlobalOrdersPage(
                      dishList: _dishList,
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
          backgroundColor: kPrimaryColor,
          child: Icon(PickupIcon.pickupIcon),
          onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => OrderPickupScreen()));
          }),
    );
  }
}
