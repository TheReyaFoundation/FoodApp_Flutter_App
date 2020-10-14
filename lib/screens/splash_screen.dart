import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'select_role_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class SplashScreen extends StatefulWidget {
  static String id = 'splash_screen';
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // fetchCountry();
    Duration delaySeconds = Duration(seconds: 3);
    Future.delayed(delaySeconds, () async {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => SelectRoleScreen(),
          ),
          (route) => false);
    });
  }

  // void fetchCountry() async {
  //   print('fetching country');
  //   var countryData = await LocationHelper().fetchCountryFromGeoCode();
  //   if (countryData != null) {
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     prefs.setString('countryCode', countryData['short_name']);
  //     prefs.setString('countryName', countryData['long_name']);
  //     Navigator.pushAndRemoveUntil(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) => SelectRoleScreen(),
  //         ),
  //         (route) => false);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/splash.png',
              fit: BoxFit.cover,
            ),
            // SpinKitWanderingCubes(
            //   color: Colors.white,
            //   size: 50.0,
            // )
          ],
        ),
      ),
    );
  }
}
