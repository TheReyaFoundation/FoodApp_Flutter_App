import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/customer_main_screen.dart';
import 'package:foodapp_master/screens/login_screen.dart';
import 'package:foodapp_master/screens/chef/chef_main_screen.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

//customer section
void customerPage(BuildContext context) async {
  String role = 'BUYER';
  bool isCustLoggedIn = await isCustomerLoggedIn();
  if (isCustLoggedIn == true) {
    Navigator.pushNamed(context, CustomerMainScreen.id);
  } else {
    Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role)));
  }
}

//chef section
void chefPage(context) async {
  String role = 'SUPPLIER';
  bool chefIsLoggedIn = await isChefLoggedIn();
  if (chefIsLoggedIn == true) {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => ChefMainScreen()));
  } else {
    Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role)));
  }
}

// chef if chef number saved in device, if yes then logged in
Future<bool> isChefLoggedIn() async {
  String chefPhone = PreferenceUtils.getString('userPhone');
  return chefPhone != null ? true : false;
}

// chef if customer number saved in device, if yes then logged in
Future<bool> isCustomerLoggedIn() async {
  String customerPhone = PreferenceUtils.getString('customerPhone');
  return customerPhone != null ? true : false;
}
