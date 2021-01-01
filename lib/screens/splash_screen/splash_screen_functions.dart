import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/onboarding.dart';
import 'package:foodapp_master/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

void loadNextScreen(context) async {
  bool hasOnBoardingSeen = await _hasSeenOnBoarding();
  if (!hasOnBoardingSeen) {
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(
          context, OnBoarding.id, (route) => false);
    });
  } else {
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(
          context, SelectRoleScreen.id, (route) => false);
    });
  }
}

Future<bool> _hasSeenOnBoarding() async {
  bool hasSeenOnBoarding = PreferenceUtils.getBool('hasSeenOnBoarding');
  if (hasSeenOnBoarding != null && hasSeenOnBoarding == true) {
    return true;
  } else {
    return false;
  }
}
