import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'package:foodapp_master/screens/customer/customer_intro.dart';
import 'package:foodapp_master/screens/login_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chef/chef_intro.dart';
import 'customer/customer_main_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class SelectRoleScreen extends StatelessWidget {
  static String id = 'select_role_screen';
  final languages = ['English', 'Hindi'];

  void changeLanguage(BuildContext context, String value) {
    print(value);
    if (value == 'English') {
      context.locale = Locale('en', 'US');
    } else if (value == "Hindi") {
      context.locale = Locale('hi', 'IN');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Container(
              height: pHeight,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Image.asset(
                      'assets/images/main_top.png',
                      fit: BoxFit.fill,
                      height: pHeight * 0.35,
                      width: pWidth,
                    ),
                  ),
                  Positioned(
                    right: 20.0,
                    top: 40.0,
                    child: DropdownButton(
                      value: 'English',
                      iconEnabledColor: Colors.white,
                      dropdownColor: Colors.blueGrey,
                      underline: SizedBox(),
                      items: List.generate(
                          languages.length,
                          (index) => DropdownMenuItem(
                              value: languages[index],
                              child: Text(
                                languages[index],
                                style: kWhiteText,
                              ))),
                      onChanged: (value) {
                        changeLanguage(context, value);
                      },
                    ),
                  ),
                  Column(
                    children: <Widget>[
                      //header start
                      SizedBox(
                        height: pHeight * 0.125,
                      ),
                      Text(
                        'Please Select Your Role',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: pHeight * 0.04,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ).tr(),
                      SizedBox(
                        height: pHeight * 0.005,
                      ),
                      Text(
                        'You want to continue as:',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: pHeight * 0.035,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ).tr(),
                      SizedBox(
                        height: pHeight * 0.025,
                      ),
                      //header end

                      Container(
                        width:
                            constraints.maxWidth > 700.0 ? 400.0 : pWidth * 0.8,
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                RoleSelectButton(
                                  imagePath: 'assets/images/customer@3x.png',
                                  label: 'CUSTOMER'.tr(),
                                  onPress: () async {
                                    String role = 'Customer';

                                    SharedPreferences prefs =
                                        await SharedPreferences.getInstance();
                                    bool hasSeenIntro =
                                        prefs.getBool('hasSeenCustomerIntro');
                                    bool isCustLoggedIn =
                                        await isCustomerLoggedIn();
                                    if (hasSeenIntro == false) {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  ConsumerIntro(role: role)));
                                    } else {
                                      if (isCustLoggedIn == true) {
                                        Navigator.push(context,
                                            MaterialPageRoute(
                                                builder: (context) {
                                          return CustomerMainScreen();
                                        }));
                                      } else {
                                        Navigator.push(context,
                                            MaterialPageRoute(
                                                builder: (context) {
                                          return LoginScreen(role: role);
                                        }));
                                      }
                                    }

                                    // Navigator.push(
                                    //     context,
                                    //     MaterialPageRoute(
                                    //         builder: (context) =>
                                    //             CustomerMainScreen()));
                                  },
                                ),
                                SizedBox(height: pHeight * 0.03),
                                // divider start
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        thickness: 2,
                                        color:
                                            Colors.deepOrange.withOpacity(0.45),
                                      ),
                                    ),
                                    SizedBox(width: pWidth * 0.05),
                                    Text(
                                      'OR'.tr(),
                                      style: TextStyle(
                                        fontFamily: 'Calibre',
                                        fontWeight: FontWeight.bold,
                                        fontSize: pHeight * 0.02,
                                        color:
                                            Colors.deepOrange.withOpacity(0.5),
                                      ),
                                    ),
                                    SizedBox(width: pWidth * 0.05),
                                    Expanded(
                                      child: Divider(
                                        thickness: 2,
                                        color:
                                            Colors.deepOrange.withOpacity(0.45),
                                      ),
                                    ),
                                  ],
                                ),

                                // divider end

                                SizedBox(height: pHeight * 0.03),
                                RoleSelectButton(
                                  imagePath: 'assets/images/chef@3x.png',
                                  label: 'CHEF'.tr(),
                                  onPress: () async {
                                    String role = 'Chef';
                                    // bool hasSeenChefIntro = await getChefIntroFlag();
                                    bool hasSeenChefIntro = true;
                                    bool userIsLoggedIn = await isLoggedIn();
                                    if (hasSeenChefIntro == true) {
                                      if (userIsLoggedIn == true) {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    ChefHomeScreen()));
                                      } else {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    LoginScreen(
                                                      role: role,
                                                    )));
                                      }
                                    } else {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => ChefIntro(
                                                    role: role,
                                                  )));
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<bool> getChefIntroFlag() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool hasSeenChefIntro = prefs.getBool('hasSeenChefIntro') ?? false;
  return hasSeenChefIntro;
}

Future<bool> isLoggedIn() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String userPhone = prefs.getString('userPhone');
  return userPhone != null ? true : false;
}

Future<bool> isCustomerLoggedIn() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String userPhone = prefs.getString('customerPhone');
  return userPhone != null ? true : false;
}

class RoleSelectButton extends StatelessWidget {
  final String imagePath;
  final String label;
  final Function onPress;

  RoleSelectButton({this.imagePath, this.label, this.onPress});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: Container(
        child: Column(
          children: <Widget>[
            Image.asset(
              imagePath,
              height: 170.0,
            ),
            Text(
              label,
              style: TextStyle(
                  fontFamily: 'Calibre', fontSize: 20.0, color: kButtonColor),
            ),
          ],
        ),
      ),
    );
  }
}
