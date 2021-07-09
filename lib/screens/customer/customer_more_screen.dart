import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:cricview/components/custom_card.dart';
import 'package:cricview/components/language_dropdown.dart';
import 'package:cricview/components/option_text_link.dart';
import 'package:cricview/providers/customer_data_provider.dart';
import 'package:cricview/screens/customer/customer_referral_earning_screen.dart';
import 'package:cricview/screens/customer/update_bank_details_screen.dart';
import 'package:cricview/screens/onboarding_help.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:share/share.dart';
import 'package:strings/strings.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/screens/customer/customer_deliver_addresses.dart';
// import '../select_role_screen/select_role_screen.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/screens/login_screen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cricview/screens/customer/customer_edit_profile_screen.dart';
import 'package:cricview/models/user_model.dart';
import   'dart:convert';

class CustomerMoreScreen extends StatefulWidget {
  @override
  _CustomerMoreScreenState createState() => _CustomerMoreScreenState();
}

class _CustomerMoreScreenState extends State<CustomerMoreScreen> {
  bool _loading = false;
  User user;

  void _sendInvite(String referralCode) {
    Share.share(
        'CricView is a platform where Cricket Lovers can see the related news also can shop for their favourite sports items.\nInstall and enjoy CricView referral program:\n\nAndroid Play Store:\nhttps://play.google.com/store/apps/details?id=com.nexgen.cricview\n\nReferral Code: $referralCode');
  }

  void _sendReferralCode(String referralCode) {
    Share.share('$referralCode');
  }

  void _logOut(context) async {
    PreferenceUtils.setString('customerId', null);
    PreferenceUtils.setString('customerPhone', null);
    PreferenceUtils.setString('customerEmail', null);

    // Navigator.pushNamedAndRemoveUntil(
    //     context, SelectRoleScreen.id, (route) => false);
    // Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
    //     LoginScreen(role: 'Buyer')), (Route<dynamic> route) => false);
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: 'Buyer')));
  }

  void _openEmail() async {
    final Uri params = Uri(
      scheme: 'mailto',
      path: 'support@fac1world.com',
      query: 'subject=Contact From CricView APP',
    );
    var url = params.toString();
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchFaq() async {
    const url = 'https://fac1world.com/faq.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchPrivacyPolicy() async {
    const url = 'https://www.cricview.in/privacypolicy.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchTerms() async {
    const url = 'https://www.cricview.in/termsandcondition.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> _logoutConfirmDialog(context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Press logout to proceed').tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel').tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Logout').tr(),
              onPressed: () {
                Navigator.of(context).pop();
                _logOut(context);
              },
            ),
          ],
        );
      },
    );
  }

  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "buyer_more_screen");
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Map _userData = context.watch<CustomerDataProvider>().customerData;
    return Scaffold(
      appBar: AppBar(elevation: 0.0,),
      body: ModalProgressHUD(
        inAsyncCall: _userData != null ? false : true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 20.0), //T=40
                color: theme.primaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 15.0),
                        child: Container(
                          width: 70,
                          height: 70,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Text(
                              (_userData != null &&
                                      _userData.containsKey('fullName') == true)
                                  ? _userData['fullName'][0].toUpperCase()
                                  : '...',
                              style: TextStyle(
                                  fontSize: 20.0,
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor),
                            ),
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
                          _userData != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      camelize(_userData.containsKey('fullName')
                                          ? _userData['fullName']
                                          : "..."),
                                      style: theme.textTheme.headline2
                                          .copyWith(color: Colors.white),
                                    ),
                                    Text(
                                      camelize(_userData['phoneNumber']),
                                      style: theme.textTheme.headline3
                                          .copyWith(color: Colors.white),
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        user = User.fromJson(_userData);
                                        bool updateUser = await Navigator.push(
                                          (context),
                                          CupertinoPageRoute(
                                            builder: (context) {
                                              return CustomerEditProfileScreen(
                                                userData: user,
                                              );
                                            },
                                          ),
                                        );
                                        if (updateUser == true) {
                                          context.read<CustomerDataProvider>().getUserData();
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Text(
                                            'EDIT PROFILE'.tr(),
                                            style: theme.textTheme.headline3
                                                .copyWith(color: Colors.white),
                                          ),
                                          SizedBox(width: 5.0),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 12.0,
                                            color: Colors.white,
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                )
                              : SpinKitThreeBounce(
                                  color: Colors.white,
                                  size: 30.0,
                                )
                        ],
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              Column(
                children: [
                  CustomCard(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                      child: Column(
                        children: [
                          OptionTextLink(
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                      builder: (context) =>
                                          CustomerReferralEarningScreen(
                                            customerData: _userData,
                                          )));
                            },
                            text: 'My Referrals'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () {
                              _sendInvite(_userData['referralCode'] ?? '');
                            },
                            text: 'Refer & Earn'.tr(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Referral Code'.tr(),
                                style: theme.textTheme.headline3,
                              ),
                              // Spacer(),
                              InkWell(
                                onTap: () {
                                  _sendReferralCode(
                                      _userData['referralCode'] ?? '');
                                },
                                onLongPress: () {
                                  Clipboard.setData(new ClipboardData(
                                          text:
                                              _userData['referralCode'] ?? ''))
                                      .then((_) {
                                    Scaffold.of(context).showSnackBar(SnackBar(
                                        content: Text(
                                            "Referral code was copied to clipboard")));
                                  });
                                },
                                child: _userData != null
                                    ? Chip(
                                        label: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            '${_userData['referralCode'].toString()}',
                                            style: theme.textTheme.headline3,
                                          ),
                                        ),
                                      )
                                    : SpinKitThreeBounce(
                                        color: theme.primaryColor,
                                        size: 30.0,
                                      ),
                              ),
                            ],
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
                          OptionTextLink(
                            onPressed: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (context) =>
                                        CustomerDeliveryAddresses()),
                              );
                            },
                            text: 'Delivery Addresses'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.0),
                  CustomCard(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                      child: Row(
                        children: [
                          Text(
                            'Language'.tr(),
                            style: theme.textTheme.headline3,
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
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
                            onPressed: _launchTerms,
                            text: 'Terms & Conditions'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: _launchPrivacyPolicy,
                            text: 'Privacy Policy'.tr(),
                          ),
                          // OptionTextLink(
                          //   onPressed: _launchFaq,
                          //   text: 'FAQs'.tr(),
                          // ),
                          OptionTextLink(
                            onPressed: () {
                              Navigator.push((context),
                                  CupertinoPageRoute(builder: (context) {
                                return OnBoardingHelp();
                              }));
                            },
                            text: 'Help'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () {
                              _logoutConfirmDialog(context);
                            },
                            text: 'Log out'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40.0),
            ],
          ),
        ),
      ),
    );
  }
}
