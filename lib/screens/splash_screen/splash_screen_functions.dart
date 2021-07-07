import 'package:flutter/material.dart';
import 'package:cricview/screens/onboarding.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/screens/cricview/index.dart';

void loadNextScreen(context) async {
  bool hasOnBoardingSeen = await _hasSeenOnBoarding();
  if (!hasOnBoardingSeen) {
    Future.delayed(Duration(seconds: 1), () {
      Navigator.pushNamedAndRemoveUntil(
          context, OnBoarding.id, (route) => false);
    });
  } else {
    Future.delayed(Duration(seconds: 1), () {
      Navigator.pushNamedAndRemoveUntil(
          context, CricViewMainScreen.id, (route) => false);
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
