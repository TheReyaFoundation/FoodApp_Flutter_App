import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:foodapp_master/screens/onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';
import 'select_role_screen.dart';

class SplashScreen extends StatefulWidget {
  static String id = 'splash_screen';
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _fetchCountry();
  }

  void _fetchCountry() async {
    var countryData = await CountryDataProvider().getCountryData();
    if (countryData != null) {
      bool hasOnBoardingSeen = await _hasSeenOnBoarding();
      if (!hasOnBoardingSeen) {
        Future.delayed(Duration(seconds: 3), () {
          Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(builder: (context) => OnBoarding()),
              (route) => false);
        });
      } else {
        Future.delayed(Duration(seconds: 3), () {
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => SelectRoleScreen(),
              ),
              (route) => false);
        });
      }
    } else {
      Toast.show('Failed to get country data', context, duration: 50);
    }
  }

  Future<bool> _hasSeenOnBoarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('hasSeenOnBoarding') != null &&
        prefs.getBool('hasSeenOnBoarding') == true) {
      return true;
    } else {
      return false;
    }
  }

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
              'assets/images/splash_screen.jpg',
              fit: BoxFit.fill,
            ),
            SpinKitWanderingCubes(
              color: Colors.white,
              size: 50.0,
            )
          ],
        ),
      ),
    );
  }
}
