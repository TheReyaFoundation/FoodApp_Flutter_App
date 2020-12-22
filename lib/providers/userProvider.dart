import 'package:flutter/foundation.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  bool _loading = false;
  UserModel _customerData;

  get loading => _loading;
  get userData => _customerData;

  void fetchCustomerData() async {
    _loading = true;
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String getCurrentUserPhone = prefs.getString('customerPhone');

    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);
    if (userDetails != null) {
      _customerData = userDetails['User'];
      _loading = false;
      notifyListeners();
    } else {
      _loading = false;
      notifyListeners();
    }
  }
}
