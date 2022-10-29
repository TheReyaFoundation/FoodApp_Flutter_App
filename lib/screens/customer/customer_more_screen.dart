import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp/components/custom_dialog_box.dart';
import 'package:foodapp/screens/login_screen.dart';
import 'package:logger/logger.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stringr/stringr.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/custom_card.dart';
import '../../components/language_dropdown.dart';
import '../../components/option_text_link.dart';
import '../../models/user_model.dart';
import '../../providers/customer_data_provider.dart';
import '../../services/user_data.dart';
import '../onboarding_help.dart';
import '../select_role_screen/select_role_functions.dart';
import '../select_role_screen/select_role_screen.dart';
import 'customer_deliver_addresses.dart';
import 'customer_referral_earning_screen.dart';
import 'customer_update_basic_form.dart';
import 'update_bank_details_screen.dart';

class CustomerMoreScreen extends StatefulWidget {
  const CustomerMoreScreen({super.key});

  @override
  State<CustomerMoreScreen> createState() => _CustomerMoreScreenState();
}

class _CustomerMoreScreenState extends State<CustomerMoreScreen> {
  final bool _loading = false;
  late User user;
  bool customerLoggedIn  = false;

  @override
  void initState() {
    customerLoggedIn = isCustomerLoggedIn();
    Logger().e("print customerLoggedIn Value $customerLoggedIn");
    super.initState();
  }


  void _sendInvite(String referralCode) {
    Share.share(
        'FAC App is a medium for connecting Home Chefs with their local community to serve homemade food.\n\nInstall and enjoy FAC referral program:\n\nAndroid Play Store\nhttps://play.google.com/store/apps/details?id=com.fac1world.foodapp\n\nIOS App Store\nhttps://apps.apple.com/app/fac-kitchen-food-app/id1532452418\n\nReferral Code: $referralCode');
  }

  void _sendReferralCode(String referralCode) {
    Share.share(referralCode);
  }

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('userPhone');
    prefs.remove('customerId');
    prefs.remove('customerPhone');
    prefs.remove('customerEmail');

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
    const url = 'https://fac1world.com/privacy-policy.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchTerms() async {
    const url = 'https://fac1world.com/terms-and-conditions.html';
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
          title: const Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Press logout to proceed').tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel').tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Logout').tr(),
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
    Map<String, dynamic> userData =
        context.watch<CustomerDataProvider>().customerData;
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: userData != null ? false : true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 20.0),
                color: theme.primaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        height: 50,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            (userData.containsKey('fullName') == true)
                                ? userData['fullName'][0].toUpperCase()
                                : 'G',
                            style: TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      //Name & Button
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //Name
                          userData != null 
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    (customerLoggedIn) ? Text(
                                      (userData.containsKey('fullName')
                                              ? userData['fullName']
                                              : "...")
                                          .toString()
                                          .camelCase(),
                                      style: theme.textTheme.headline2!
                                          .copyWith(color: Colors.white),
                                    ) : Text(
                                      "Guest",
                                      style: theme.textTheme.headline2!
                                          .copyWith(color: Colors.white),
                                    ),
                                    (customerLoggedIn) ? Text(
                                      (userData['phoneNumber'])
                                          .toString()
                                          .camelCase(),
                                      style: theme.textTheme.headline3!
                                          .copyWith(color: Colors.white),
                                    ) : Container(),
                                  ],
                                )
                              : const SpinKitThreeBounce(
                                  color: Colors.white,
                                  size: 30.0,
                                ),
                          const SizedBox(height: 5.0),
                          InkWell(
                            // splashColor: Colors.black,
                            onTap: () async {
                              if(customerLoggedIn){
                                user = User.fromJson(userData);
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
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  'EDIT PROFILE'.tr(),
                                  style: theme.textTheme.headline3!
                                      .copyWith(color: Colors.white),
                                ),
                                const SizedBox(width: 5.0),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 12.0,
                                  color: Colors.white,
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
              const SizedBox(height: 12.0),
              Column(
                children: [
                  CustomCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 5.0),
                      child: Column(
                        children: [
                          OptionTextLink(
                            onPressed: () {
                              if(customerLoggedIn){
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                      builder: (context) =>
                                          CustomerReferralEarningScreen(
                                            customerData: userData,
                                          )));
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                            },
                            text: 'My Referrals'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () {
                              if(customerLoggedIn){
                                _sendInvite(userData['referralCode'] ?? '');
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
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
                                  if(customerLoggedIn){
                                    _sendReferralCode(
                                      userData['referralCode'] ?? '');
                                  }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                                  
                                },
                                onLongPress: () {
                                  if(customerLoggedIn){
                                    Clipboard.setData(ClipboardData(
                                          text: userData['referralCode'] ?? ''))
                                      .then((_) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                "Referral code was copied to clipboard")));
                                  });
                                  }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                                  
                                },
                                child: userData != null
                                    ? Chip(
                                        label: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            (userData['referralCode'].toString()=="null") ? "Not Assigned" : userData['referralCode'].toString(),
                                            style: theme.textTheme.headline3,
                                          ),
                                        ),
                                      )
                                    :  SpinKitThreeBounce(
                                        color: theme.primaryColor,
                                        size: 30.0,
                                      ),
                              ),
                            ],
                          ),
                          OptionTextLink(
                            onPressed: () async {
                              if(customerLoggedIn){
                                var userDetails = await UserData()
                                  .getCustomerData(
                                      phoneNumber: userData['phoneNumber']);
                              // // print("UserDetails ${userDetails['User']}");
                              if (userDetails != null) {
                                Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                        builder: (context) =>
                                            UpdateBankDetailsScreen(
                                              userData: userDetails['User'],
                                            )));
                              }
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                            },
                            text: 'Update Bank Details'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () async {
                              if(customerLoggedIn){
                                Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (context) =>
                                        CustomerDeliveryAddresses(isFromCart: false,)),
                              );
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                              
                            },
                            text: 'Delivery Addresses'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  CustomCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 5.0),
                      child: Row(
                        children: [
                          Text(
                            'Language',
                            style: theme.textTheme.headline3,
                          ).tr(),
                          const Spacer(),
                          const LanguageDropdown(
                            textColor: Colors.black,
                            dropdownColor: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  CustomCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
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
                                return const OnBoardingHelp();
                              }));
                            },
                            text: 'Help'.tr(),
                          ),
                          OptionTextLink(
                            onPressed: () {
                              if(customerLoggedIn){
                                _logoutConfirmDialog(context);
                              }else{
                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                              }
                              
                            },
                            text: 'Log out'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40.0),
            ],
          ),
        ),
      ),
    );
  }
}
