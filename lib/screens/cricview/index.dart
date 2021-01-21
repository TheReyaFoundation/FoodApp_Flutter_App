import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/cricview_home_index.dart';
import 'package:foodapp_master/screens/cricview/TalentHunt/talent_hunt_index.dart ';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'package:carousel_slider/carousel_slider.dart';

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
      Container(
        child: Center(child: Text("COMING SOON")),
      ),
      Container(
        child: Center(child: Text("COMING SOON")),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 10,
        backgroundColor: Colors.white,
        title: Container(
          margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
            child: Image.asset("assets/icons/logo.png",height: 30,)),
        actions: [
          IconButton(
            onPressed: () {  },
            icon: Icon(Icons.notifications,color: Colors.black,)
          )
        ],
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
          BottomNavigationBarItem(
            label: 'Games'.tr(),
            icon: Icon(
              Icons.games,
            ),
          ),
          BottomNavigationBarItem(
            label: 'Acedmics'.tr(),
            icon: Icon(
              Icons.book,
            ),
          ),
        ],
        onTap: (index){
          if(index == 1){
            Navigator.pushNamed(context, SelectRoleScreen.id);
          }else{
            setState(() {
              _selectedPage = index;
            });
          }

        },


      ),
    );
  }
}
