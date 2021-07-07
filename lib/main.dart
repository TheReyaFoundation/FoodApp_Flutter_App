import 'package:flutter/material.dart';
import 'package:cricview/providers/gst_and_commission_provider.dart';
import 'package:cricview/screens/chef/chef_main_screen.dart';
import 'package:cricview/providers/cart_data.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:provider/provider.dart';
import 'package:cricview/screens/customer/customer_cart_screen.dart';
import 'screens/chef/orders_list_screen/chef_orders_list.dart';
import 'package:cricview/providers/global_dish_provider.dart';
import 'screens/chef/order_pickup_screen.dart';
import 'screens/select_role_screen/select_role_screen.dart';
import 'screens/splash_screen/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:cricview/providers/chef_data_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cricview/services/local_notification.dart';
import 'package:cricview/providers/theme_color_provider.dart';
import 'package:cricview/screens/onboarding.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/screens/customer/customer_main_screen.dart';
import 'package:cricview/screens/cricview/index.dart';
import 'package:cricview/screens/cricview/CricviewHome/view_news_screen.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_news_screen.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_video_screen.dart';
import 'package:cricview/screens/cricview/video_player_test.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:cricview/providers/customer_data_provider.dart';
import 'package:cricview/coming_soon.dart';
import 'package:cricview/screens/track_orders.dart';
import 'package:cricview/screens/cricview/TalentHunt/talent_hunt_index.dart';
import 'package:cricview/providers/customer_orders_provider.dart';
import 'package:cricview/providers/liveScoreProvider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_analytics/observer.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocalNotification localNotification = LocalNotification();
  await localNotification.init();
  await PreferenceUtils.init();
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
        path: 'assets/translations',
        // <-- change patch to your
        fallbackLocale: Locale('en', 'US'),
        saveLocale: true,
        child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final FirebaseAnalytics analytics = FirebaseAnalytics();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeColorProvider()),
        ChangeNotifierProvider(create: (_) => GstAndCommissionProvider()),
        ChangeNotifierProvider(create: (_) => CartData()),
        ChangeNotifierProvider(create: (_) => CricviewHomeProvider()),
        ChangeNotifierProvider(create: (_) => CustomerDataProvider()),
        ChangeNotifierProvider(create: (_) => CustomerOrdersProvider()),
        ChangeNotifierProvider(create: (_) => ChefDataProvider()),
        ChangeNotifierProvider(create: (_) => GlobalDishProvider()),
        ChangeNotifierProvider(create: (_) => LiveScoreProvider()),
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
              primaryTextTheme: TextTheme(
                  headline6: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w400)),
              textTheme: TextTheme(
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
                  padding: EdgeInsets.only(top: 5.0),
                  buttonColor: themeData.primaryColor,
                  textTheme: ButtonTextTheme.primary)),
          initialRoute: SplashScreen.id,
          routes: {
            "test": (_) => App(),
            SelectRoleScreen.id: (context) => SelectRoleScreen(),
            SplashScreen.id: (context) => SplashScreen(),
            OnBoarding.id: (context) => OnBoarding(),
            CustomerMainScreen.id: (context) => CustomerMainScreen(),
            ChefMainScreen.id: (context) => ChefMainScreen(),
            ChefOrdersList.id: (context) => ChefOrdersList(),
            OrderPickupScreen.id: (context) => OrderPickupScreen(),
            CricViewMainScreen.id: (_) => CricViewMainScreen(),
            ViewNewsScreen.id: (_) => ViewNewsScreen(),
            CustomerCartScreen.id: (_) => CustomerCartScreen(),
            AllNewsScreen.id: (_) => AllNewsScreen(),
            PackageDeliveryTrackingPage.id: (_) =>
                PackageDeliveryTrackingPage(),
            ComingSoon.id: (_) => ComingSoon(),
            TalentHuntIndex.id: (_) => TalentHuntIndex(),
            AllVideoScreen.id: (_) => AllVideoScreen(),
            // ChefAddMenuItemScreenUpdated.id : (_) => ChefAddMenuItemScreenUpdated(),
          },
          navigatorObservers: [
            FirebaseAnalyticsObserver(analytics: analytics),
          ],
        );
      }),
    );
  }
}
