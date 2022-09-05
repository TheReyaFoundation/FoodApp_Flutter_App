import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/nearby_dish_provider.dart';
import '../../providers/cart_data.dart';
import '../../providers/customer_data_provider.dart';
import '../../providers/global_dish_provider.dart';
import '../../providers/joined_chefs_provider.dart';
import '../../providers/user_location_data.dart';
import '../../services/notification_token.dart';
import '../../utilities/constants.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../select_role_screen/select_role_screen.dart';
import 'customer_cart_screen.dart';
import 'customer_fav_kitchen_screen.dart';
import 'customer_home_screen.dart';
import 'customer_more_screen.dart';
import 'customer_orders_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  static String id = 'customer_main_screen';

  const CustomerMainScreen({super.key});
  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  // var notificationToken = NotificationToken();
  int _selectedPage = 0;

  @override
  initState() {
    super.initState();
    //fetch local cart
    resetDishImages();
    GlobalDishProvider().fetchDishes();
  }

  void resetDishImages() async {
    PreferenceUtils.setString('dishImages', jsonEncode({}));
  }

  List<Widget> _buildScreens() {
    return [
      const CustomerHomeScreen(),
      const CustomerFavKitchenScreen(),
      CustomerCartScreen(),
      CustomerOrdersScreen(),
      CustomerMoreScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    int cartItemCount = context.watch<CartData>().cartItemCount;
    return WillPopScope(
      onWillPop: () async {
        if (Navigator.canPop(context)) {
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => SelectRoleScreen()),
              (route) => false);
          return true;
        }
        return false;
      },
      child: Scaffold(
        body: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => NearbyDishProvider(),
            ),
            ChangeNotifierProvider(create: (_) => CustomerDataProvider()),
            ChangeNotifierProvider(create: (_) => UserLocationData()),
            ChangeNotifierProvider(create: (_) => GlobalDishProvider()),
            ChangeNotifierProvider(create: (_) => JoinedChefsProvider()),
          ],
          child: _buildScreens()[_selectedPage],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedPage,
          showUnselectedLabels: true,
          selectedItemColor: kCustomerPrimaryColor,
          unselectedItemColor: CupertinoColors.systemGrey,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          items: [
            BottomNavigationBarItem(
              label: 'Home'.tr(),
              icon: const Icon(Icons.home),
            ),
            BottomNavigationBarItem(
              label: 'Kitchens'.tr(),
              icon: const Icon(Icons.restaurant),
            ),
            BottomNavigationBarItem(
              label: 'Cart'.tr(),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart),
                  if (cartItemCount > 0)
                    Positioned(
                      top: -5.0,
                      right: -5.0,
                      child: Container(
                        width: 15.0,
                        height: 15.0,
                        decoration: const BoxDecoration(
                            color: kCustomerPrimaryColor,
                            shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            cartItemCount.toString(),
                            style: const TextStyle(
                                fontSize: 8.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                ],
              ),
            ),
            BottomNavigationBarItem(
              label: 'Orders'.tr(),
              icon: const Icon(Icons.history),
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
