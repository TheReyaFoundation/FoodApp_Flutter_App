import 'package:flutter/material.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:foodapp_master/providers/gst_and_commission_provider.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:foodapp_master/services/notification_token.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(
    EasyLocalization(
        supportedLocales: [
          Locale('en', 'US'),
          Locale('hi', 'IN'),
          Locale('kn', 'IN'),
          Locale('te', 'IN'),
          Locale('ml', 'IN'),
          Locale('ta', 'IN'),
          Locale('gu', 'IN'),
          Locale('bn', 'IN'),
        ],
        path: 'assets/translations', // <-- change patch to your
        fallbackLocale: Locale('en', 'US'),
        saveLocale: true,
        child: MyApp()),
  );
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  var notificationToken = NotificationToken();
  @override
  void initState() {
    super.initState();
    notificationToken.initialize(context);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // FutureProvider(create: (_) => CountryDataProvider().getCountryData()),
        ChangeNotifierProvider(create: (_) => GstAndCommissionProvider()),
        ChangeNotifierProvider(create: (_) => CartData()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: AppBarTheme(
              iconTheme: IconThemeData(color: Colors.black),
              color: Colors.white,
              textTheme: TextTheme(
                  headline6: TextStyle(fontSize: 17.0, color: Colors.black)),
            ),
            bottomSheetTheme: BottomSheetThemeData(
                backgroundColor: Colors.black.withOpacity(0))),
        initialRoute: '/splash_screen',
        routes: {
          '/': (context) => SelectRoleScreen(),
          '/splash_screen': (context) => SplashScreen(),
          '/chef_home': (context) => ChefHomeScreen(),
        },
      ),
    );
  }
}
