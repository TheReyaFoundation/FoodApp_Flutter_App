import 'package:flutter/material.dart';
import 'package:foodapp_master/components/language_dropdown.dart';
import 'package:foodapp_master/screens/select_role_screen/select_role_functions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'components/select_role_button.dart';
import 'package:provider/provider.dart';
import 'package:foodapp_master/providers/theme_color_provider.dart';
import 'package:foodapp_master/screens/select_role_screen/components/custom_divider.dart';
import 'package:foodapp_master/screens/cricview/index.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:foodapp_master/utilities/constants.dart';

class SelectRoleScreen extends StatefulWidget {
  static String id = 'select_role_screen';

  @override
  _SelectRoleScreenState createState() => _SelectRoleScreenState();
}

class _SelectRoleScreenState extends State<SelectRoleScreen> {



  @override
  Widget build(BuildContext context) {
    Intl.defaultLocale = 'en_US';
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Container(
              width: screenSize.width,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned(
                    top: 0,
                    left: 0,
                    // child: Image.asset(
                    //   'assets/images/main_top.png',
                    //   fit: BoxFit.fill,
                      height: screenSize.height * 0.35,
                      width: screenSize.width,
                    // ),
                    child: Container(
                      height: screenSize.height * 0.35,
                      width: screenSize.width,
                      decoration: BoxDecoration(
                        gradient: new LinearGradient(
                            colors: [
                              Color.fromRGBO(62, 46, 213,1),
                              Color.fromRGBO(212, 14, 81,1),
                            ],
                            begin: FractionalOffset(0.0, 0.0),
                            end:  FractionalOffset(0.0, 1.0),
                            stops: [0.0, 1.0],
                            // tileMode: TileMode.clamp
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20.0,
                    top: 30.0,
                    child: LanguageDropdown(),
                  ),
                  Positioned(
                    left: 0,
                    top: 30.0,
                    child: FlatButton.icon(
                        onPressed: (){
                          Navigator.pushAndRemoveUntil(context,
                              MaterialPageRoute(builder: (BuildContext context) {
                                return CricViewMainScreen();
                              })
                              , (route) => false);
                        },
                        icon: Icon(Icons.arrow_back,color: Colors.white,),
                        label: Center(
                          child: Text("Go Back",
                            style: TextStyle(
                                color: Colors.white
                          ),),
                        )
                    ),
                  ),
                  Column(
                    children: <Widget>[
                      //header start
                      SizedBox(height: screenSize.height * 0.125),
                      Text(
                        'Please Select Your Role',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headline1
                            .copyWith(color: Colors.white),
                      ).tr(),
                      SizedBox(height: screenSize.height * 0.025),
                      Container(
                        width: screenSize.width * 0.8,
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
                                  imagePath: 'assets/icons/buyer_icon.png',
                                  label: 'BUYER'.tr(),
                                  onPress: () {
                                    PreferenceUtils.setInt("userTypeForRole", userTypeBuyer);
                                    context
                                        .read<ThemeColorProvider>()
                                        .changeThemeColor('customer');
                                    customerPage(context);
                                  },
                                ),
                                SizedBox(height: screenSize.height * 0.03),
                                // divider start
                                CustomDivider(screenSize: screenSize),
                                // divider end
                                SizedBox(height: screenSize.width * 0.03),
                                RoleSelectButton(
                                  imagePath: 'assets/icons/supplier_icon.png',
                                  label: 'SELLER'.tr(),
                                  onPress: () async {
                                    PreferenceUtils.setInt("userTypeForRole", userTypeSeller);
                                    context
                                        .read<ThemeColorProvider>()
                                        .changeThemeColor('chef');
                                    chefPage(context);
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
