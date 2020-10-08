import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
    );
  }
}
