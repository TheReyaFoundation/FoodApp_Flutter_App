import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/screens/terms_and_conditions.dart';

import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class ChefJoinBasicForm extends StatefulWidget {
  ChefJoinBasicForm({
    @required this.tabController,
    @required this.phoneNumber,
    @required this.otp,
    this.isCustomer,
  });

  final TabController tabController;
  final String phoneNumber;
  final String otp;
  final bool isCustomer;

  @override
  _ChefJoinBasicFormState createState() => _ChefJoinBasicFormState();
}

class _ChefJoinBasicFormState extends State<ChefJoinBasicForm> {
  final _basicFormKey = GlobalKey<FormState>();
  bool isCompleted;

  String _appId = 'food';
  String _requestType = 'verify';
  String _type = 'provider_consumer';
  String _name;
  String _phone;
  String _email;
  String _referralCode;

  Widget buildNameInput() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter your name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name".tr(), hintTextStr: "Full Name"),
      onSaved: (value) {
        setState(() {
          _name = value;
        });
      },
    );
  }

  Widget buildPhoneInput() {
    return TextFormField(
      readOnly: true,
      initialValue: widget.phoneNumber,
      style: kInputTextStyle,
      decoration: InputDecoration(
        hintText: 'Mobile Number'.tr(),
        hintStyle: kInputTextStyle,
        // prefix: Text('+91 ', style: kInputPrefixTextStyle),
      ),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        setState(() {
          _phone = value;
        });
      },
    );
  }

  Widget buildEmailInput() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (!RegExp(
                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
            .hasMatch(value)) {
          return 'Please enter a valid email'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email".tr(), hintTextStr: "Email"),
      onSaved: (value) {
        setState(() {
          _email = value;
        });
      },
    );
  }

  Widget buildReferralInput() {
    return TextFormField(
      style: kInputTextStyle,
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Referral Code".tr(), hintTextStr: "Referral Code"),
      onSaved: (value) {
        setState(() {
          _referralCode = value;
        });
      },
    );
  }

  Widget buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState.validate()) {
          _basicFormKey.currentState.save();

          SharedPreferences prefs = await SharedPreferences.getInstance();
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

          prefs.setString('userJoinBasicData', jsonEncode(userJoinBasicData));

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
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              width: double.infinity,
              child: Form(
                key: _basicFormKey,
                child: Column(
                  children: [
                    // full name
                    buildNameInput(),
                    SizedBox(height: 25.0),
                    buildPhoneInput(),
                    SizedBox(height: 25.0),
                    buildEmailInput(),
                    SizedBox(height: 25.0),
                    if (!widget.isCustomer) buildReferralInput(),
                    // SizedBox(height: 30.0),
                    // buildSubmitButton(),

                    SizedBox(height: 20.0),
                    Column(
                      children: [
                        Text('By joining, you are agreeing to our').tr(),
                        SizedBox(height: 5.0),
                        InkWell(
                          onTap: () {
                            // Navigator.push(
                            //     context,
                            //     MaterialPageRoute(
                            //         builder: (context) =>
                            //             TermsAndConditions()));
                            _launchTermsAndConditionsURL();
                          },
                          child: Text(
                            'Terms & Conditions'.tr(),
                            style: TextStyle(color: kPrimaryColor),
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 40.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 5.0),
        Container(
          child: buildSubmitButton(),
        ),
        SizedBox(height: 15.0),
      ],
    );
  }
}
