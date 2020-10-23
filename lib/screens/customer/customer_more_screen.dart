import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/custom_card.dart';
import 'package:foodapp_master/components/language_dropdown.dart';
import 'package:foodapp_master/components/option_text_link.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/screens/customer/customer_referral_earning_screen.dart';
import 'package:foodapp_master/screens/customer/update_bank_details_screen.dart';
import 'package:foodapp_master/screens/privacy_policy.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'package:foodapp_master/screens/terms_and_conditions.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:share/share.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:url_launcher/url_launcher.dart';
import '../help_screen.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerMoreScreen extends StatefulWidget {
  @override
  _CustomerMoreScreenState createState() => _CustomerMoreScreenState();
}

class _CustomerMoreScreenState extends State<CustomerMoreScreen> {
  bool _loading = false;
  String _profileImageUrl;

  void _sendInvite(String referralCode) {
    Share.share(
        'FAC App is a medium for connecting Home Chefs with their local community to serve homemade food.\n\nInstall and enjoy FAC referral program:\nhttps://play.google.com/store/apps/details?id=com.fac1world.foodapp\n\nReferral Code: $referralCode');
  }

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('customerId', null);
    prefs.setString('customerPhone', null);
    prefs.setString('customerEmail', null);

    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SelectRoleScreen()),
        (route) => false);
  }

  _openEmail() async {
    const url = 'mailto:support@fac1world.com?subject=Contact From FOOD APP';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    Map _userData = context.watch<CustomerDataProvider>().customerData;
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 20.0),
                color: kCustomerPrimaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            _userData != null
                                ? _userData['fullName'][0].toUpperCase()
                                : '...',
                            style: TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                                color: kCustomerPrimaryColor),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.0),
                      //Name & Button
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //Name
                          Text(
                            _userData != null
                                ? _userData['fullName']
                                : 'loading...',
                            style: TextStyle(
                                fontFamily: 'Calibre',
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                fontSize: 22.0),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              _userData != null
                  ? Column(
                      children: [
                        CustomCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5.0),
                            child: Column(
                              children: [
                                OptionTextLink(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (context) =>
                                                CustomerReferralEarningScreen()));
                                  },
                                  text: 'My Referrals'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    _sendInvite(
                                        _userData['referralCode'] ?? '');
                                  },
                                  text: 'Send Invitation'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (context) =>
                                                UpdateBankDetailsScreen()));
                                  },
                                  text: 'Update Bank Details'.tr(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 12.0),
                        CustomCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5.0),
                            child: Row(
                              children: [
                                Text(
                                  'Language',
                                  style: kOptionLinkTextStyle,
                                ).tr(),
                                Spacer(),
                                LanguageDropdown(
                                  textColor: Colors.black,
                                  dropdownColor: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 12.0),
                        CustomCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20.0, vertical: 5.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                OptionTextLink(
                                  onPressed: () {
                                    _openEmail();
                                  },
                                  text: 'Contact Us'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    Navigator.push((context),
                                        CupertinoPageRoute(builder: (context) {
                                      return TermsAndConditions();
                                    }));
                                  },
                                  text: 'Term’s & Conditions'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    Navigator.push((context),
                                        CupertinoPageRoute(builder: (context) {
                                      return PrivacyPolicy();
                                    }));
                                  },
                                  text: 'Privacy Policy'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    Navigator.push((context),
                                        CupertinoPageRoute(builder: (context) {
                                      return HelpScreen();
                                    }));
                                  },
                                  text: 'Help'.tr(),
                                ),
                                OptionTextLink(
                                  onPressed: () {
                                    _logOut(context);
                                  },
                                  text: 'Log out'.tr(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
              SizedBox(height: 40.0),
            ],
          ),
        ),
      ),
    );
  }
}
