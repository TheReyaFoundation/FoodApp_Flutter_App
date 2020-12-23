import 'package:flutter/material.dart';
import 'package:foodapp_master/providers/gst_and_commission_provider.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'file:///C:/Users/Jayant%20Dhingra/Desktop/grevity/nexgen/FoodApp_Flutter_App/lib/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:foodapp_master/services/local_notification.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocalNotification localNotification = LocalNotification();
  await localNotification.init();
  PreferenceUtils.init();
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
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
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
