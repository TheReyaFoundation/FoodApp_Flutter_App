import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/screens/chef/dashboard_screen/chef_dashboard_page.dart';
import 'package:foodapp_master/screens/chef/more_screen/chef_more_screen.dart';
import 'package:foodapp_master/components/my_flutter_app_icons.dart';
import 'package:foodapp_master/screens/chef/orders_screen/chef_orders_screen.dart';
import 'package:provider/provider.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/screens/chef/my_kitchen_screen/chef_my_kitchen_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefMainScreen extends StatefulWidget {
  static String id = 'chef_main_screen';
  @override
  _ChefMainScreenState createState() => _ChefMainScreenState();
}

class _ChefMainScreenState extends State<ChefMainScreen> {
  int _selectedPage = 1;

  initState() {
    super.initState();
    resetDishImages();
  }

  List<Widget> _buildScreens() {
    return [
      ChefOrdersScreen(),
      ChefMyKitchenScreen(),
      ChefDashboardPage(),
      ChefMoreScreen(),
    ];
  }

  //this will reset the saved dish images in my kitchen screen
  void resetDishImages() async {
    PreferenceUtils.setString('dishImages', jsonEncode({}));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WillPopScope(
      onWillPop: () {
        if (Navigator.canPop(context)) {
          Navigator.pushNamedAndRemoveUntil(
              context, SelectRoleScreen.id, (route) => false);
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
          selectedItemColor: theme.primaryColor,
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
