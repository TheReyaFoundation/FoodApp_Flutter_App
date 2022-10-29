import 'package:flutter/material.dart';

import '../../utilities/shared_pref/shared_pref_util.dart';
import '../chef/chef_main_screen.dart';
import '../customer/customer_main_screen.dart';
import '../login_screen.dart';

//customer section
void customerPage(BuildContext context) async {
  String role = 'Customer';
  bool isCustLoggedIn = isCustomerLoggedIn();
  // if (isCustLoggedIn == true) {
  //   Navigator.pushNamed(context, CustomerMainScreen.id);
  // } else {
  //   Navigator.push(context,
  //       MaterialPageRoute(builder: (context) => LoginScreen(role: role)));
  // }
   Navigator.pushNamed(context, CustomerMainScreen.id);
}

//chef section
void chefPage(context) async {
  String role = 'Chef';
  bool chefIsLoggedIn = await isChefLoggedIn();
  if (chefIsLoggedIn == true) {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const ChefMainScreen()));
  } else {
    Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role)));
  }
}

// chef if chef number saved in device, if yes then logged in
Future<bool> isChefLoggedIn() async {
  String chefPhone = PreferenceUtils.getString('userPhone')??'';
  return chefPhone.isNotEmpty ? true : false;
}

// chef if customer number saved in device, if yes then logged in
bool isCustomerLoggedIn() {
  String customerPhone = PreferenceUtils.getString('customerPhone')??'';
  return customerPhone.isNotEmpty ? true : false;
}
