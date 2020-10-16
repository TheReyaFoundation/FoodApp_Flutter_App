import 'package:flutter/foundation.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerDataProvider extends ChangeNotifier {
  CustomerDataProvider() {
    getUserData();
  }

  Map _customerData;

  get customerData => _customerData;

  void getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String getCurrentUserPhone = prefs.getString('customerPhone');
    print('CustomerPhone: $getCurrentUserPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);
    if (userDetails != null) {
      _customerData = userDetails['User'];
      notifyListeners();
    }
  }
}
