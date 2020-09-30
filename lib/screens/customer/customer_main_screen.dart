import 'package:flutter/material.dart';

import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/customer/customer_cart_screen.dart';
import 'package:foodapp_master/screens/customer/customer_fav_kitchen_screen.dart';
import 'package:foodapp_master/screens/customer/customer_home_screen.dart';
import 'package:foodapp_master/state_management/NearbyDishProvider.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/user_location_data.dart';
import 'package:persistent_bottom_nav_bar/persistent-tab-view.dart';
import 'package:provider/provider.dart';

import 'customer_orders_screen.dart';

class CustomerMainScreen extends StatelessWidget {
  final PersistentTabController _controller =
      PersistentTabController(initialIndex: 0);

  List<Widget> _buildScreens() {
    return [
      CustomerHomeScreen(),
      CustomerFavKitchenScreen(),
      CustomerCartScreen(tabController: _controller),
      CustomerOrdersScreen(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: Icon(Icons.home),
        title: ("Home"),
        activeColor: kCustomerPrimaryColor,
        inactiveColor: CupertinoColors.systemGrey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.restaurant),
        title: ("My Fav Kitchens"),
        activeColor: kCustomerPrimaryColor,
        inactiveColor: CupertinoColors.systemGrey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.shopping_cart),
        title: ("Cart"),
        activeColor: kCustomerPrimaryColor,
        inactiveColor: CupertinoColors.systemGrey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.person),
        title: ("Account"),
        activeColor: kCustomerPrimaryColor,
        inactiveColor: CupertinoColors.systemGrey,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // FutureProvider<List<DishModel>>(
        //   create: (_) => NearbyDishProvider().loadNearbyDishes(),
        // ),
        ChangeNotifierProvider(
          create: (_) => NearbyDishProvider(),
        ),
        ChangeNotifierProvider(create: (_) => UserLocationData()),
        ChangeNotifierProvider(create: (_) => CartData()),
      ],
      child: PersistentTabView(
        controller: _controller,
        screens: _buildScreens(),
        items: _navBarsItems(),
        confineInSafeArea: true,
        backgroundColor: Colors.white,
        handleAndroidBackButtonPress: true,
        resizeToAvoidBottomInset:
            true, // This needs to be true if you want to move up the screen when keyboard appears.
        stateManagement: true,
        hideNavigationBarWhenKeyboardShows:
            true, // Recommended to set 'resizeToAvoidBottomInset' as true while using this argument.
        decoration: NavBarDecoration(
          borderRadius: BorderRadius.circular(10.0),
          colorBehindNavBar: Colors.white,
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black12,
                blurRadius: 10.0,
                offset: Offset(0.0, 0.70))
          ],
        ),
        popAllScreensOnTapOfSelectedTab: true,
        itemAnimationProperties: ItemAnimationProperties(
          // Navigation Bar's items animation properties.
          duration: Duration(milliseconds: 200),
          curve: Curves.ease,
        ),
        screenTransitionAnimation: ScreenTransitionAnimation(
          // Screen transition animation on change of selected tab.
          animateTabTransition: true,
          curve: Curves.ease,
          duration: Duration(milliseconds: 200),
        ),

        navBarStyle: NavBarStyle.style6,
      ),
    );
  }
}
