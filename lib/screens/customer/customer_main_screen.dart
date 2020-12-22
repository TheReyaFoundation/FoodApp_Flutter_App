import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/providers/NearbyDishProvider.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/providers/global_dish_provider.dart';
import 'package:foodapp_master/providers/joined_chefs_provider.dart';
import 'package:foodapp_master/screens/customer/customer_cart_screen.dart';
import 'package:foodapp_master/screens/customer/customer_fav_kitchen_screen.dart';
import 'package:foodapp_master/screens/customer/customer_home_screen.dart';
import 'package:foodapp_master/screens/customer/customer_more_screen.dart';
import 'file:///C:/Users/Jayant%20Dhingra/Desktop/grevity/nexgen/FoodApp_Flutter_App/lib/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/services/notification_token.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/user_location_data.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'customer_orders_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerMainScreen extends StatefulWidget {
  @override
  _CustomerMainScreenState createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  var notificationToken = NotificationToken();
  int _selectedPage = 0;

  initState() {
    super.initState();
    //fetch local cart
    resetDishImages();
    GlobalDishProvider().fetchDishes();
  }

  void resetDishImages() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('dishImages', jsonEncode({}));
  }

  List<Widget> _buildScreens() {
    return [
      CustomerHomeScreen(),
      CustomerFavKitchenScreen(),
      CustomerCartScreen(),
      CustomerOrdersScreen(),
      CustomerMoreScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    int cartItemCount = context.watch<CartData>().cartItemCount;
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
            // FutureProvider<List<DishModel>>(
            //   create: (_) => NearbyDishProvider().loadNearbyDishes(),
            // ),
            ChangeNotifierProvider(
              create: (_) => NearbyDishProvider(),
            ),
            ChangeNotifierProvider(create: (_) => CustomerDataProvider()),
            ChangeNotifierProvider(create: (_) => UserLocationData()),
            // ChangeNotifierProvider(create: (_) => CartData()),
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
              icon: Icon(Icons.home),
            ),
            BottomNavigationBarItem(
              label: 'Kitchens'.tr(),
              icon: Icon(Icons.restaurant),
            ),
            BottomNavigationBarItem(
              label: 'Cart'.tr(),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.shopping_cart),
                  if (cartItemCount > 0)
                    Positioned(
                      top: -5.0,
                      right: -5.0,
                      child: Container(
                        width: 15.0,
                        height: 15.0,
                        decoration: BoxDecoration(
                            color: kCustomerPrimaryColor,
                            shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            cartItemCount.toString(),
                            style: TextStyle(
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
              icon: Icon(Icons.history),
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
