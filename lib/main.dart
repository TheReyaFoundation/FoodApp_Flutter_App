import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:food_app/providers/cart_data.dart';
import 'package:food_app/providers/gst_and_commission_provider.dart';
import 'package:food_app/providers/theme_color_provider.dart';
import 'package:food_app/screens/chef/chef_main_screen.dart';
import 'package:food_app/screens/chef/order_pickup_screen.dart';
import 'package:food_app/screens/chef/orders_list_screen/chef_orders_list.dart';
import 'package:food_app/screens/customer/customer_main_screen.dart';
import 'package:food_app/screens/onboarding.dart';
import 'package:food_app/screens/select_role_screen/select_role_screen.dart';
import 'package:food_app/screens/splash_screen/splash_screen.dart';
import 'package:food_app/services/local_notification.dart';
import 'package:food_app/utilities/constants.dart';
import 'package:food_app/utilities/shared_pref/shared_pref_util.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  LocalNotification localNotification = LocalNotification();
  await localNotification.init();
  await PreferenceUtils.init();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(
    EasyLocalization(
        supportedLocales: const [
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
        fallbackLocale: const Locale('en', 'US'),
        saveLocale: true,
        child: MyApp()),
  );
}

class MyApp extends StatelessWidget with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeColorProvider()),
        ChangeNotifierProvider(create: (_) => GstAndCommissionProvider()),
        ChangeNotifierProvider(create: (_) => CartData()),
      ],
      child: Consumer<ThemeColorProvider>(builder: (context, themeData, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: ThemeData(
            // brightness: Brightness.light,
              primaryColor: themeData.primaryColor,
              accentColor: themeData.primaryColor,
              buttonColor: themeData.primaryColor,
              primaryColorBrightness: Brightness.dark,
              fontFamily: 'Calibre',
              primaryTextTheme: const TextTheme(
                  headline6: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w400)),
              textTheme: const TextTheme(
                //Large text
                headline1: TextStyle(
                  fontSize: 25.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                //Large subtext
                subtitle1: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w500,
                ),
                //Page title
                headline2: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                //Page subtitle
                subtitle2: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w500,
                  color: kLightColor,
                ),
                bodyText1: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                bodyText2: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w500,
                  color: kLightColor,
                ),
                //small text
                headline3: TextStyle(
                  fontSize: 15.0,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                //Extra small text
                headline4: TextStyle(
                  fontSize: 11.0,
                  color: kLightColor,
                  fontWeight: FontWeight.w600,
                ),
                button: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              buttonTheme: ButtonThemeData(
                  padding: const EdgeInsets.only(top: 5.0),
                  buttonColor: themeData.primaryColor,
                  textTheme: ButtonTextTheme.primary)),
          initialRoute: SplashScreen.id,
          routes: {
            SelectRoleScreen.id: (context) => SelectRoleScreen(),
            SplashScreen.id: (context) => SplashScreen(),
            OnBoarding.id: (context) => OnBoarding(role: '',),
            CustomerMainScreen.id: (context) => CustomerMainScreen(),
            ChefMainScreen.id: (context) => ChefMainScreen(),
            ChefOrdersList.id: (context) => ChefOrdersList(),
            OrderPickupScreen.id: (context) => OrderPickupScreen(),
          },
        );
      }),
    );
  }
}

void showLocationPermissionDeniedDialog(BuildContext context) {
  showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Denied').tr(),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              const Text('Go to Settings and Please provide location permission to move forward').tr(),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Settings').tr(),
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
          ),
        ],
      )
  );
}