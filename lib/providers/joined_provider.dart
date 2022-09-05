import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/user_data.dart';

class JoinedProvider extends ChangeNotifier {
  List<Map> joinedChefs = [];

  Future<void> getJoinedProviders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? getCurrentUserPhone = prefs.getString('customerPhone');
    if (getCurrentUserPhone != null) {
      var userDetails =
          await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

      if (userDetails != null) {
        List joinedProviderIds = userDetails['User']['joinedProviderIds'];
        if (joinedProviderIds != []) {
          for (var providerId in joinedProviderIds) {
            Map? userData = await UserData().getChefWithId(providerId);
            if (userData != null) {
              joinedChefs.add(userData['User']);
              notifyListeners();
            }
          }
        }
      }
    }
  }
}
