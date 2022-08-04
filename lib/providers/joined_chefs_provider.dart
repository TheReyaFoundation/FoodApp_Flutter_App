import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/user_data.dart';

class JoinedChefsProvider extends ChangeNotifier {
  JoinedChefsProvider() {
    getJoinedProviders();
  }

  List<Map>? _chefs;
  List<Map>? _filteredChefs;

  get chefs => _chefs;
  get filteredChefs => _filteredChefs;

  void getJoinedProviders() async {
    if(_filteredChefs!=null) {
      _filteredChefs?.clear();
    }
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? getCurrentUserPhone = prefs.getString('customerPhone');
    if (getCurrentUserPhone != null) {
      var userDetails =
          await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);
      if (userDetails != null) {
        List joinedProviderIds = userDetails['User']['joinedProviderIds'];
        if (joinedProviderIds != []) {
          _chefs = [];
          _filteredChefs = [];
          for (var providerId in joinedProviderIds) {
            Map? userData = await UserData().getChefWithId(providerId);
            if (userData != null) {
              _chefs?.add(userData['User']);
              _filteredChefs?.add(userData['User']);
            }
          }
          notifyListeners();
        } else {
          _filteredChefs?.clear();
          notifyListeners();
        }
      }
    }
  }

  void searchJoinedChefs(String value) {
    if (value.isNotEmpty) {
      if(_chefs!=null) {
        List<Map> newList = _chefs!
          .where((Map element) =>
              element['fullName'].toLowerCase().contains(value.toLowerCase()))
          .toList();
          _filteredChefs = newList;
          notifyListeners();
      }
    } else {
      _filteredChefs = _chefs;
      notifyListeners();
    }
  }
}
