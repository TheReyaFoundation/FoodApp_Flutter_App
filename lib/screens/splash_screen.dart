import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:toast/toast.dart';
import 'select_role_screen.dart';
import 'package:easy_localization/easy_localization.dart';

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
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => SelectRoleScreen(),
          ),
          (route) => false);
    } else {
      Toast.show('Failed to get country data', context, duration: 50);
    }
  }

  @override
  Widget build(BuildContext context) {
    // List deviceLanguage = Localizations.localeOf(context).toString().split('_');
    // context.locale = Locale(deviceLanguage[0], deviceLanguage[1]);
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
