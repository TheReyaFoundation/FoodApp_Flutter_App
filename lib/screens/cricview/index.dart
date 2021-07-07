// import 'package:cricview/screens/cricview/CricviewHome/live_Games.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cricview/screens/cricview/CricviewHome/cricview_home_index.dart';
import 'package:cricview/screens/cricview/TalentHunt/talent_hunt_index.dart ';
import 'package:easy_localization/easy_localization.dart';

// import 'package:cricview/screens/select_role_screen/select_role_screen.dart';
import 'package:cricview/utilities/size_config.dart';

// import 'package:carousel_slider/carousel_slider.dart';
import 'package:cricview/providers/theme_color_provider.dart';
import 'package:cricview/screens/select_role_screen/select_role_functions.dart';
import 'package:cricview/screens/login_screen.dart';

import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:provider/provider.dart';

// import 'package:cricview/providers/liveScoreProvider.dart';

class CricViewMainScreen extends StatefulWidget {
  static String id = "cricview_main_screen";

  @override
  _CricViewMainScreenState createState() => _CricViewMainScreenState();
}

class _CricViewMainScreenState extends State<CricViewMainScreen> {
  int _selectedPage = 0;

  List<Widget> _buildScreens() {
    return [
      CricViewHomeIndex(),
      Container(),
      TalentHuntIndex(),
      // LiveGames(false),
      // Container(
      //   child: Center(child: Text("COMING SOON")),
      // ),
      // Container(
      //   child: Center(child: Text("COMING SOON")),
      // ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    // final colorProvider = Provider.of<>(context);
    final theme = Theme.of(context);
    // return MultiProvider(
    //   providers: [
    //     ChangeNotifierProvider(create: (_) => LiveScoreProvider()),
    //   ],
    //   child:
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Container(
          margin:
              EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
          child: Image.asset(
            "assets/images/logo.png",
            height: 33,
            width: 90,
          ),
        ),
        // actions: [
        //   IconButton(
        //     onPressed: () {  },
        //     icon: Icon(Icons.notifications,color: Colors.black,)
        //   )
        // ],
      ),
      body: _buildScreens()[_selectedPage],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedPage,
        showUnselectedLabels: true,
        selectedItemColor: theme.primaryColor,
        unselectedItemColor: CupertinoColors.systemGrey,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            label: 'Home'.tr(),
            icon: Icon(
              Icons.home,
            ),
          ),
          BottomNavigationBarItem(
            label: 'Shop'.tr(),
            icon: Icon(
              Icons.shopping_cart,
            ),
          ),
          BottomNavigationBarItem(
            label: 'Talent Hunt'.tr(),
            icon: Icon(
              Icons.local_fire_department_outlined,
            ),
          ),
          // BottomNavigationBarItem(
          //   label: 'Live Games'.tr(),
          //   icon: Icon(
          //     Icons.games,
          //   ),
          // ),
          // BottomNavigationBarItem(
          //   label: 'Academy'.tr(),
          //   icon: Icon(
          //     Icons.book,
          //   ),
          // ),
        ],
        onTap: (index) {
          if (index == 1) {
            int userType = PreferenceUtils.getInt("userTypeForRole");
            print(userType == userTypeSeller);
            if (userType != userTypeBuyer && userType != userTypeSeller) {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => LoginScreen(role: 'Buyer'),
                    settings: RouteSettings(name: 'login_screen')),
              );
              // Navigator.pushNamed(context, SelectRoleScreen.id);
            } else {
              if (userType == userTypeBuyer) {
                context.read<ThemeColorProvider>().changeThemeColor('customer');
                customerPage(context);
              } else {
                context.read<ThemeColorProvider>().changeThemeColor('chef');
                chefPage(context);
              }
            }
          } else {
            setState(() {
              _selectedPage = index;
            });
          }
        },
      ),
    );
    // );
  }
}
