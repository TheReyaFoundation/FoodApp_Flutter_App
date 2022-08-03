import 'package:flutter/foundation.dart';

import '../services/user_data.dart';
import '../utilities/shared_pref/shared_pref_util.dart';

class ChefDataProvider extends ChangeNotifier {
  ChefDataProvider() {
    getChefData();
  }
  Map? _chefData;

  get chefData => _chefData;

  void getChefData() async {
    String? phoneNumber = PreferenceUtils.getString('userPhone');
    if (phoneNumber != null) {
      var userDetails =
          await UserData().getCustomerData(phoneNumber: phoneNumber);
      if (userDetails != null) {
        _chefData = userDetails['User'];
        notifyListeners();
      } else {
        _chefData = null;
        notifyListeners();
      }
    }else{
       _chefData = null;
       notifyListeners();
    }
  }
}
