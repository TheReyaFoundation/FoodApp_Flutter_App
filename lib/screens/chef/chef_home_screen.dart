import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/screens/chef/chef_dashboard_page.dart';
import 'package:foodapp_master/screens/chef/chef_more_screen.dart';
import 'package:foodapp_master/screens/chef/chef_orders_page.dart';
import 'file:///C:/Users/Jayant%20Dhingra/Desktop/grevity/nexgen/FoodApp_Flutter_App/lib/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/components/my_flutter_app_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chef_my_kitchen_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefHomeScreen extends StatefulWidget {
  @override
  _ChefHomeScreenState createState() => _ChefHomeScreenState();
}

class _ChefHomeScreenState extends State<ChefHomeScreen> {
  int _selectedPage = 1;

  initState() {
    super.initState();
    resetDishImages();
  }

  List<Widget> _buildScreens() {
    return [
      ChefOrdersPage(),
      ChefMyKitchenScreen(),
      ChefDashboardPage(),
      ChefMoreScreen(),
    ];
  }

  void resetDishImages() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('dishImages', jsonEncode({}));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (Navigator.canPop(context)) {
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => SelectRoleScreen()),
              (route) => false);
          return null;
        }
        return null;
      },
      child: Scaffold(
        body: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ChefDataProvider(),
            ),
          ],
          child: _buildScreens()[_selectedPage],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedPage,
          showUnselectedLabels: true,
          selectedItemColor: kPrimaryColor,
          unselectedItemColor: CupertinoColors.systemGrey,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              label: 'Orders'.tr(),
              icon: Icon(
                MyFlutterApp.orders,
              ),
            ),
            BottomNavigationBarItem(
              label: 'My Kitchen'.tr(),
              icon: Icon(MyFlutterApp.my_kitchen),
            ),
            BottomNavigationBarItem(
              label: 'Dashboard'.tr(),
              icon: Icon(MyFlutterApp.dashboard),
            ),
            BottomNavigationBarItem(
              label: 'More'.tr(),
              icon: Icon(Icons.dehaze),
            )
          ],
          onTap: (index) {
            setState(() {
              _selectedPage = index;
            });
          },
        ),
      ),
    );
  }
}
