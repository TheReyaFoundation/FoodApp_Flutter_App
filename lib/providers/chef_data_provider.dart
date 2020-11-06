import 'package:flutter/foundation.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChefDataProvider extends ChangeNotifier {
  ChefDataProvider() {
    getChefData();
  }
  Map _chefData;

  get chefData => _chefData;

  void getChefData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String phoneNumber = prefs.getString('userPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: phoneNumber);
    if (userDetails != null) {
      _chefData = userDetails['User'];
      notifyListeners();
    } else {
      _chefData = null;
      notifyListeners();
    }
  }
}
