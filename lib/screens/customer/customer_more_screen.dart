import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:provider/provider.dart';
import 'package:share/share.dart';
import 'package:strings/strings.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/custom_card.dart';
import '../../components/language_dropdown.dart';
import '../../components/option_text_link.dart';
import '../../models/user_model.dart';
import '../../providers/customer_data_provider.dart';
import '../../services/user_data.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../onboarding_help.dart';
import '../select_role_screen/select_role_screen.dart';
import 'customer_deliver_addresses.dart';
import 'customer_referral_earning_screen.dart';
import 'customer_update_basic_form.dart';
import 'update_bank_details_screen.dart';

class CustomerMoreScreen extends StatefulWidget {
  @override
  _CustomerMoreScreenState createState() => _CustomerMoreScreenState();
}

class _CustomerMoreScreenState extends State<CustomerMoreScreen> {
  bool _loading = false;
  User user;

  void _sendInvite(String referralCode) {
    Share.share(
        'FAC App is a medium for connecting Home Chefs with their local community to serve homemade food.\n\nInstall and enjoy FAC referral program:\n\nAndroid Play Store\nhttps://play.google.com/store/apps/details?id=com.fac1world.foodapp\n\nIOS App Store\nhttps://apps.apple.com/app/fac-kitchen-food-app/id1532452418\n\nReferral Code: $referralCode');
  }

  void _sendReferralCode(String referralCode) {
    Share.share('$referralCode');
  }

  void _logOut(context) async {
    PreferenceUtils.setString('customerId', null);
    PreferenceUtils.setString('customerPhone', null);
    PreferenceUtils.setString('customerEmail', null);

    Navigator.pushNamedAndRemoveUntil(
        context, SelectRoleScreen.id, (route) => false);
  }

  void _openEmail() async {
    final Uri params = Uri(
      scheme: 'mailto',
      path: 'support@fac1world.com',
      query: 'subject=Contact From FOOD APP',
    );
    var url = params.toString();
    await launch(url);
    // if (await canLaunch(url)) {
    //   await launch(url);
    // } else {
    //   throw 'Could not launch $url';
    // }
  }

  void _launchFaq() async {
    const url = 'https://fac1world.com/faq.html';
    await launch(url, forceWebView: true, enableJavaScript: true);
    // if (await canLaunch(url)) {
    //   await launch(url, forceWebView: true, enableJavaScript: true);
    // } else {
    //   throw 'Could not launch $url';
    // }
  }

  void _launchPrivacyPolicy() async {
    const url = 'https://fac1world.com/privacy-policy.html';
    await launch(url, forceWebView: true, enableJavaScript: true);
    // if (await canLaunch(url)) {
    //   await launch(url, forceWebView: true, enableJavaScript: true);
    // } else {
    //   throw 'Could not launch $url';
    // }
  }

  void _launchTerms() async {
    const url = 'https://fac1world.com/terms-and-conditions.html';
    await launch(url, forceWebView: true, enableJavaScript: true);
    // if (await canLaunch(url)) {
    //   await launch(url, forceWebView: true, enableJavaScript: true);
    // } else {
    //   throw 'Could not launch $url';
    // }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Map _userData = context.watch<CustomerDataProvider>().customerData;
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _userData != null ? false : true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 20.0),
                color: theme.primaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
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
                                  ],
                                )
                              : SpinKitThreeBounce(
                                  color: Colors.white,
                                  size: 30.0,
                                ),
                          SizedBox(height: 5.0),
                          InkWell(
                            onTap: () async {
                              user = User.fromJson(_userData);
                              bool updateUser = await Navigator.push(
                                (context),
                                MaterialPageRoute(
                                  builder: (context) {
                                    return CustomerUpdateBasicForm(
                                      userData: user,
                                    );
                                  },
                                ),
                              );
                              if (updateUser == true) {
                                context
                                    .read<CustomerDataProvider>()
                                    .getUserData();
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
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Icon(
                                    Icons.arrow_forward_ios,
                                    size: 12.0,
                                    color: Colors.white,
                                  ),
                                )
                              ],
                            ),
                          ),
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
                                'Referral Code',
                                style: theme.textTheme.headline3,
                              ).tr(),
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
                            onPressed: () async {
                              var userDetails = await UserData()
                                  .getCustomerData(
                                      phoneNumber: _userData['phoneNumber']);
                              // print("UserDetails");
                              if (userDetails != null) {
                                Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                        builder: (context) =>
                                            UpdateBankDetailsScreen(
                                              userData: userDetails['User'],
                                            )));
                              }
                            },
                            text: 'Update Bank Details'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () async {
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
                            'Language',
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
                          OptionTextLink(
                            onPressed: _launchFaq,
                            text: 'FAQs'.tr(),
                          ),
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
