import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/screens/customer/customer_home_screen.dart';
import 'package:foodapp_master/screens/terms_and_conditions.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/chef_join_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_main_screen.dart';

class CustomerJoinScreen extends StatefulWidget {
  CustomerJoinScreen({
    @required this.phoneNumber,
    @required this.otp,
  });

  final String phoneNumber;
  final String otp;

  @override
  _CustomerJoinScreenState createState() => _CustomerJoinScreenState();
}

class _CustomerJoinScreenState extends State<CustomerJoinScreen> {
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

  Widget buildNameInput() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter your name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name", hintTextStr: "Full Name"),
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
        hintText: 'Mobile Number',
        hintStyle: kInputTextStyle,
        prefix: Text('+91 ', style: kInputPrefixTextStyle),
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
          return 'Please enter a valid email';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email", hintTextStr: "Email"),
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
          labelTextStr: "Referral Code", hintTextStr: "Referral Code"),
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

          bool register = await UserAccount().registerCustomer(userJoinData);

          if (register == true) {
            setState(() => _loading = false);
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => CustomerMainScreen()),
                ModalRoute.withName('/'));
          } else {
            setState(() {
              _loading = false;
              _message = 'Something went wrong please try again';
            });
          }
        }
      },
      text: 'JOIN',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Join As Customer',
          style: kWhiteText,
        ),
        backgroundColor: kPrimaryColor,
        iconTheme: kWhiteAppBarIconColor,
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
                  buildNameInput(),
                  SizedBox(height: 25.0),
                  buildPhoneInput(),
                  SizedBox(height: 25.0),
                  buildEmailInput(),
                  SizedBox(height: 25.0),
                  buildReferralInput(),
                  SizedBox(height: 30.0),
                  buildSubmitButton(),
                  SizedBox(height: 20.0),
                  ShowMessage(message: _message, isError: true),
                  SizedBox(height: 20.0),
                  Column(
                    children: [
                      Text('By joining, you are agreeing to our'),
                      SizedBox(height: 5.0),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => TermsAndConditions()));
                        },
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) {
                              return TermsAndConditions();
                            }));
                          },
                          child: Text(
                            'Terms & Conditions',
                            style: TextStyle(color: kPrimaryColor),
                          ),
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
    );
  }
}
