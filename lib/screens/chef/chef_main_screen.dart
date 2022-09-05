import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/my_flutter_app_icons.dart';
import '../../providers/chef_data_provider.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../select_role_screen/select_role_screen.dart';
import 'dashboard_screen/chef_dashboard_page.dart';
import 'more_screen/chef_more_screen.dart';
import 'my_kitchen_screen/chef_my_kitchen_screen.dart';
import 'orders_screen/chef_orders_screen.dart';

class ChefMainScreen extends StatefulWidget {
  static String id = 'chef_main_screen';

  const ChefMainScreen({super.key});
  @override
  State<ChefMainScreen> createState() => _ChefMainScreenState();
}

class _ChefMainScreenState extends State<ChefMainScreen> {
  int _selectedPage = 1;

  @override
  initState() {
    super.initState();
    resetDishImages();
  }

  List<Widget> _buildScreens() {
    return [
      const ChefOrdersScreen(),
      const ChefMyKitchenScreen(),
      const ChefDashboardPage(),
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
      onWillPop: () async {
        if (Navigator.canPop(context)) {
          Navigator.pushNamedAndRemoveUntil(
              context, SelectRoleScreen.id, (route) => false);
          return true;
        }
        return false;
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
              icon: const Icon(
                MyFlutterApp.orders,
              ),
            ),
            BottomNavigationBarItem(
              label: 'My Kitchen'.tr(),
              icon: const Icon(MyFlutterApp.mykitchen),
            ),
            BottomNavigationBarItem(
              label: 'Dashboard'.tr(),
              icon: const Icon(MyFlutterApp.dashboard),
            ),
            BottomNavigationBarItem(
              label: 'More'.tr(),
              icon: const Icon(Icons.dehaze),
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
