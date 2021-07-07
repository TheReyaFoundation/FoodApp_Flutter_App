import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/providers/chef_data_provider.dart';
import 'package:cricview/screens/chef/dashboard_screen/chef_dashboard_page.dart';
import 'package:cricview/screens/chef/more_screen/chef_more_screen.dart';
import 'package:cricview/components/my_flutter_app_icons.dart';
import 'package:cricview/screens/chef/orders_screen/chef_orders_screen.dart';
import 'package:provider/provider.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../select_role_screen/select_role_screen.dart';
import 'package:cricview/screens/chef/my_kitchen_screen/chef_my_kitchen_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/screens/chef/orders_list_screen/chef_orders_list.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ChefMainScreen extends StatefulWidget {
  static String id = 'seller_main_screen';
  @override
  _ChefMainScreenState createState() => _ChefMainScreenState();
}

class _ChefMainScreenState extends State<ChefMainScreen> {
  int _selectedPage = 0;

  initState() {
    super.initState();
    resetDishImages();
  }

  List<Widget> _buildScreens() {
    return [
      ChefOrdersList(),
      ChefMyKitchenScreen(),
      ChefOrdersScreen(),
      ChefMoreScreen(),
    ];
  }

  //this will reset the saved dish images in my kitchen screen
  void resetDishImages() async {
    PreferenceUtils.setString('dishImages', jsonEncode({}));
  }

  @override
  Widget build(BuildContext context) {
    FirebaseAnalytics().setUserProperty(
        name: "buyer_or_seller", value: "seller");

    final theme = Theme.of(context);
    // return WillPopScope(
    //   onWillPop: () {
    //     if (Navigator.canPop(context)) {
    //       Navigator.pushNamedAndRemoveUntil(
    //           context, SelectRoleScreen.id, (route) => false);
    //       return null;
    //     }
    //     return null;
    //   }, child:
      return Scaffold(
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
                Icons.store,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Products'.tr(),
              icon: Icon(Icons.apartment_rounded),
            ),
            BottomNavigationBarItem(
              label: 'Dashboard'.tr(),
              icon: Icon(Icons.dashboard),
            ),
            BottomNavigationBarItem(
              label: 'Account'.tr(),
              icon: Icon(Icons.person),
            )
          ],
          onTap: (index) {
            setState(() {
              _selectedPage = index;
            });
          },
        ),
      );
  }
}
