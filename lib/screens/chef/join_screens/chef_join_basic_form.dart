import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../components/large_button.dart';
import '../../../utilities/input_decoration_style.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';

class ChefJoinBasicForm extends StatefulWidget {
  const ChefJoinBasicForm({
    super.key,
    required this.tabController,
    required this.phoneNumber,
    required this.otp,
    this.isCustomer,
  });

  final TabController tabController;
  final String phoneNumber;
  final String otp;
  final bool? isCustomer;

  @override
  State<ChefJoinBasicForm> createState() => _ChefJoinBasicFormState();
}

class _ChefJoinBasicFormState extends State<ChefJoinBasicForm> {
  final _basicFormKey = GlobalKey<FormState>();
  late bool isCompleted;

  final String _appId = 'food';
  final String _requestType = 'verify';
  final String _type = 'provider_consumer';
  String _name = '';
  String _phone = '';
  String _email = '';
  String _referralCode = '';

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
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name".tr(), hintTextStr: "Full Name"),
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
        hintStyle: theme.textTheme.bodyText2,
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
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email".tr(), hintTextStr: "Email"),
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
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Referral Code".tr(), hintTextStr: "Referral Code"),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _referralCode = value;
          });
        }
      },
    );
  }

  Widget buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState!.validate()) {
          _basicFormKey.currentState?.save();

          Map userJoinBasicData = {
            'appId': _appId,
            'requestType': _requestType,
            'fullName': _name,
            'phoneNumber': _phone,
            'email': _email,
            'referredBy': _referralCode,
            'otpValue': widget.otp,
            'type': _type,
          };

          PreferenceUtils.setString(
              'userJoinBasicData', jsonEncode(userJoinBasicData));

          setState(() {
            isCompleted = true;
          });

          widget.tabController.animateTo(widget.tabController.index + 1);
        }
      },
      text: 'NEXT'.tr(),
    );
  }

  _launchTermsAndConditionsURL() async {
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
    return Column(
      children: [
        Expanded(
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
                    if (!widget.isCustomer!) buildReferralInput(theme),

                    const SizedBox(height: 20.0),
                    Column(
                      children: [
                        const Text('By joining, you are agreeing to our').tr(),
                        const SizedBox(height: 5.0),
                        InkWell(
                          onTap: () {
                            _launchTermsAndConditionsURL();
                          },
                          child: Text(
                            'Terms & Conditions'.tr(),
                            style: TextStyle(color: theme.primaryColor),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 40.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5.0),
        Container(
          child: buildSubmitButton(),
        ),
        const SizedBox(height: 15.0),
      ],
    );
  }
}
