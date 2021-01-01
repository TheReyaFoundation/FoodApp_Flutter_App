import 'package:flutter/foundation.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

class ChefDataProvider extends ChangeNotifier {
  ChefDataProvider() {
    getChefData();
  }
  Map _chefData;

  get chefData => _chefData;

  void getChefData() async {
    String phoneNumber = PreferenceUtils.getString('userPhone');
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
