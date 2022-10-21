import 'package:easy_localization/easy_localization.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/large_button.dart';
import '../../components/show_message.dart';
import '../../main.dart';
import '../../models/country_data_model.dart';
import '../../providers/country_data_provider.dart';
import '../../services/user_account.dart';
import '../../utilities/constants.dart';
import 'customer_main_screen.dart';

class CustomerJoinScreen extends StatefulWidget {
  const CustomerJoinScreen({
    super.key,
    required this.phoneNumber,
    required this.otp,
  });

  final String phoneNumber;
  final String otp;

  @override
  State<CustomerJoinScreen> createState() => _CustomerJoinScreenState();
}

class _CustomerJoinScreenState extends State<CustomerJoinScreen>
    with WidgetsBindingObserver {
  final _basicFormKey = GlobalKey<FormState>();
  bool? isCompleted;
  bool _loading = false;
  String _message = '';

  final String _appId = 'food';
  final String _type = 'consumer';
  String _name = '';
  String _phone = '';
  String _email = '';
  String _referralCode = '';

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
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter your name'.tr();
          }
        }
        return null;
      },
      decoration: InputDecoration(
          labelText: "Full Name".tr(), hintText: "Full Name".tr()),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _name = value;
          });
        }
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
        if (value != null) {
          setState(() {
            _phone = value;
          });
        }
      },
    );
  }

  Widget buildEmailInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty || !EmailValidator.validate(value)) {
            return 'Please enter a valid email'.tr();
          }
        }
        return null;
      },
      decoration:
          InputDecoration(labelText: "Email".tr(), hintText: "Email".tr()),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _email = value;
          });
        }
      },
    );
  }

  Widget buildReferralInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      decoration: InputDecoration(
          labelText: "Referral Code".tr(), hintText: "Referral Code".tr()),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _referralCode = value;
          });
        }
      },
    );
  }

  Widget buildSubmitButton(BuildContext context) {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState!.validate()) {
          _basicFormKey.currentState?.save();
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
          // // // print(userJoinData);
          CountryDataModel? countryData =
              await CountryDataProvider().getCountryData();
          // // // print(countryData);
          if (countryData != null) {
            bool register =
                await UserAccount().registerCustomer(userJoinData, countryData);
            // // // print(register);
            if (register == true) {
              setState(() => _loading = false);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CustomerMainScreen()),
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
            return showLocationPermissionDeniedDialog(context);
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              width: double.infinity,
              child: Form(
                key: _basicFormKey,
                child: Column(
                  children: [
                    // full name
                    buildNameInput(theme),
                    const SizedBox(height: 25.0),
                    buildPhoneInput(theme),
                    const SizedBox(height: 25.0),
                    buildEmailInput(theme),
                    const SizedBox(height: 25.0),
                    buildReferralInput(theme),
                    const SizedBox(height: 30.0),
                    buildSubmitButton(context),
                    const SizedBox(height: 20.0),
                    ShowMessage(message: _message, isError: true),
                    const SizedBox(height: 20.0),
                    Column(
                      children: [
                        const Text('By joining, you are agreeing to our').tr(),
                        const SizedBox(height: 5.0),
                        GestureDetector(
                          onTap: _launchTermsAndConditionsURL,
                          child: Text(
                            'Terms & Conditions'.tr(),
                            style: const TextStyle(color: kChefPrimaryColor),
                          ).tr(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40.0),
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
