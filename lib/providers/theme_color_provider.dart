import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class ThemeColorProvider extends ChangeNotifier {
  Color _primaryColor = kCustomerPrimaryColor;

  Color get primaryColor => _primaryColor;

  void changeThemeColor(String pageSection) {
    if (pageSection == 'customer') {
      _primaryColor = kCustomerPrimaryColor;
    }
    if (pageSection == 'chef') {
      _primaryColor = kChefPrimaryColor;
    }
    notifyListeners();
  }
}
