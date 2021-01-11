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
import 'package:foodapp_master/services/notification_token.dart';
import 'package:foodapp_master/providers/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/providers/user_location_data.dart';
import 'package:provider/provider.dart';
import '../select_role_screen/select_role_screen.dart';
import 'customer_orders_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

class CustomerMainScreen extends StatefulWidget {
  static String id = 'customer_main_screen';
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
    PreferenceUtils.setString('dishImages', jsonEncode({}));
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
              icon: Icon(Icons.home),
            ),
            BottomNavigationBarItem(
              label: 'My Suppliers'.tr(),
              icon: Icon(Icons.apartment_rounded),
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
              label: 'History'.tr(),
              icon: Icon(Icons.history),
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
      ),
    );
  }
}
