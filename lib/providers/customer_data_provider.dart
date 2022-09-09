import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/user_data.dart';

class CustomerDataProvider extends ChangeNotifier {
  CustomerDataProvider() {
    getUserData();
  }

  Map<String, dynamic> _customerData = {};

  get customerData => _customerData;

  void getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // // // print((prefs.getString('customerPhone')));
    String? getCurrentUserPhone = prefs.getString('customerPhone');
    // // print('CustomerPhone: $getCurrentUserPhone');
    if (getCurrentUserPhone != null) {
      var userDetails =
          await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);
      // // print("userDetails $userDetails");
      if (userDetails != null) {
        _customerData = userDetails['User'];
        // // print("_customerData $_customerData");
        notifyListeners();
      }
    }
  }
}
