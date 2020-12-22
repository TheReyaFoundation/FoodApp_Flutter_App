import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:foodapp_master/screens/onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';
import 'select_role_screen/select_role_screen.dart';
import 'package:in_app_update/in_app_update.dart';
import 'dart:io';
import 'package:upgrader/upgrader.dart';
import 'package:foodapp_master/services/notification_token.dart';
import 'package:provider/provider.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/suspended_screen.dart';

class SplashScreen extends StatefulWidget {
  static String id = 'splash_screen';
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey();

  @override
  void initState() {
    super.initState();

    _loadNextScreen();
    // if (Platform.isAndroid) {
    //   checkForUpdate();
    // } else {
    //   _loadNextScreen();
    // }
  }

  _loadNextScreen() async {
    if (false) {
      Future.delayed(Duration(seconds: 3), () {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => SuspendedScreen(),
            ),
            (route) => false);
      });
    } else {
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
    }
  }

  // void _fetchCountry() async {
  //   var countryData = await CountryDataProvider().getCountryData();
  //   if (countryData != null) {
  //     bool hasOnBoardingSeen = await _hasSeenOnBoarding();
  //     if (!hasOnBoardingSeen) {
  //       Future.delayed(Duration(seconds: 3), () {
  //         Navigator.pushAndRemoveUntil(
  //             context,
  //             CupertinoPageRoute(builder: (context) => OnBoarding()),
  //             (route) => false);
  //       });
  //     } else {
  //       Future.delayed(Duration(seconds: 3), () {
  //         Navigator.pushAndRemoveUntil(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => SelectRoleScreen(),
  //             ),
  //             (route) => false);
  //       });
  //     }
  //   } else {
  //     Toast.show('Failed to get country data', context, duration: 50);
  //   }
  // }

  Future<bool> _hasSeenOnBoarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('hasSeenOnBoarding') != null &&
        prefs.getBool('hasSeenOnBoarding') == true) {
      return true;
    } else {
      return false;
    }
  }

  // Future<void> checkForUpdate() async {
  //   print('checking for update');
  //   InAppUpdate.checkForUpdate().then((info) {
  //     print('info ${info}');
  //     if (info.updateAvailable) {
  //       InAppUpdate.performImmediateUpdate().catchError((e) => _showError(e));
  //     } else {
  //       _loadNextScreen();
  //     }
  //   }).catchError((e) => _showError(e));
  // }

  void _showError(dynamic exception) {
    _scaffoldKey.currentState
        .showSnackBar(SnackBar(content: Text(exception.toString())));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: UpgradeAlert(
        child: Container(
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
                color: Colors.orange,
                size: 50.0,
              )
            ],
          ),
        ),
      ),
    );
  }
}
