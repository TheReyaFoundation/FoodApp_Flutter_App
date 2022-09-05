import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/user_data.dart';

class UserProvider extends ChangeNotifier {
  bool _loading = false;
  UserModel? _customerData;

  get loading => _loading;
  get userData => _customerData;

  void fetchCustomerData() async {
    _loading = true;
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? getCurrentUserPhone = prefs.getString('customerPhone');
    if (getCurrentUserPhone != null) {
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
}
