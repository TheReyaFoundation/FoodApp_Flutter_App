
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/main.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';

import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';
import 'package:url_launcher/url_launcher.dart';

import 'customer_main_screen.dart';

class CustomerJoinScreen extends StatefulWidget{
  CustomerJoinScreen({
    @required this.phoneNumber,
    @required this.otp,
  });

  final String phoneNumber;
  final String otp;

  @override
  _CustomerJoinScreenState createState() => _CustomerJoinScreenState();
}

class _CustomerJoinScreenState extends State<CustomerJoinScreen> with WidgetsBindingObserver {
  final _basicFormKey = GlobalKey<FormState>();
  bool isCompleted;
  bool _loading = false;
  String _message;

  String _appId = 'food';
  String _type = 'consumer';
  String _name;
  String _phone;
  String _email;
  String _referralCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget buildNameInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter your name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name".tr(), hintTextStr: "Full Name".tr()),
      onSaved: (value) {
        setState(() {
          _name = value;
        });
      },
    );
  }

  Widget buildPhoneInput(ThemeData theme) {
    return TextFormField(
      readOnly: true,
      initialValue: widget.phoneNumber,
      style: theme.textTheme.bodyText1,
      decoration: InputDecoration(
        hintText: 'Mobile Number'.tr(),
        hintStyle: kInputTextStyle,
      ),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        setState(() {
          _phone = value;
        });
      },
    );
  }

  Widget buildEmailInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value.isEmpty ||
            !EmailValidator.validate(value)) {
          return 'Please enter a valid email'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email".tr(), hintTextStr: "Email".tr()),
      onSaved: (value) {
        setState(() {
          _email = value;
        });
      },
    );
  }

  Widget buildReferralInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Referral Code".tr(),
          hintTextStr: "Referral Code".tr()),
      onSaved: (value) {
        setState(() {
          _referralCode = value;
        });
      },
    );
  }

  Widget buildSubmitButton(BuildContext context) {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState.validate()) {
          _basicFormKey.currentState.save();
          setState(() => _loading = true);
          Map userJoinData = {
            'appId': _appId,
            'fullName': _name,
            'phoneNumber': _phone,
            'email': _email,
            'referredBy': _referralCode,
            'otpValue': widget.otp,
            'type': _type,
          };

          CountryDataModel countryData =
              await CountryDataProvider().getCountryData();
          if (countryData != null) {
            bool register =
                await UserAccount().registerCustomer(userJoinData, countryData);
            if (register == true) {
              setState(() => _loading = false);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CustomerMainScreen()),
              );
            } else {
              setState(() {
                _loading = false;
                _message = 'Something went wrong please try again';
              });
            }
          } else {
            // Toast.show(
            //     'Please provide location permission to get your current country',
            //     context,
            //     duration: Toast.LENGTH_LONG);
            return showLocationPermissionDeniedDialog();
          }
        }
      },
      text: 'JOIN'.tr(),
    );
  }

  void _launchTermsAndConditionsURL() async {
    const url = 'https://fac1world.com/terms-and-conditions.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Join As Customer'.tr(),
          ),
        ),
        body: ModalProgressHUD(
          inAsyncCall: _loading,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              width: double.infinity,
              child: Form(
                key: _basicFormKey,
                child: Column(
                  children: [
                    // full name
                    buildNameInput(theme),
                    SizedBox(height: 25.0),
                    buildPhoneInput(theme),
                    SizedBox(height: 25.0),
                    buildEmailInput(theme),
                    SizedBox(height: 25.0),
                    buildReferralInput(theme),
                    SizedBox(height: 30.0),
                    buildSubmitButton(context),
                    SizedBox(height: 20.0),
                    ShowMessage(message: _message, isError: true),
                    SizedBox(height: 20.0),
                    Column(
                      children: [
                        Text('By joining, you are agreeing to our').tr(),
                        SizedBox(height: 5.0),
                        GestureDetector(
                          onTap: _launchTermsAndConditionsURL,
                          child: Text(
                            'Terms & Conditions'.tr(),
                            style: TextStyle(color: kChefPrimaryColor),
                          ).tr(),
                        ),
                      ],
                    ),
                    SizedBox(height: 40.0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
