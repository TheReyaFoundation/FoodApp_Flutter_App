import 'package:flutter/foundation.dart';

import '../services/user_data.dart';

class UserDataProviderWithPhone extends ChangeNotifier {
  Map? _userData;

  get userData => _userData;

  void getUserData(String chefPhone) async {
    var userDetails = await UserData().getCustomerData(phoneNumber: chefPhone);
    if (userDetails != null) {
      _userData = userDetails['User'];
      notifyListeners();
    } else {
      _userData = null;
      notifyListeners();
    }
  }
}
