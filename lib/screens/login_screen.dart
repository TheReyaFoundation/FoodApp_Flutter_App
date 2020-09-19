import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/services/otp.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/screens/otp_screen.dart';
import 'package:foodapp_master/components/login_screen_header.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({@required this.role});
  final String role;
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;
  final GlobalKey<FormState> _otpFormKey = GlobalKey<FormState>();

  String phoneNumber;
  String _message;
  bool _isError;

  //this sends otp
  _sendOtp() async {
    setState(() {
      _loading = true;
    });
    Otp otp = Otp(phoneNumber);
    var otpStatus = await otp.sendOtp();
    if (otpStatus == 'otp_sent') {
      setState(() {
        _isError = false;
        _loading = false;
        _message = 'OTP sent';
      });
      Navigator.pushReplacement(
          context,
          CupertinoPageRoute(
              builder: (context) => OTPScreen(
                    phoneNumber: phoneNumber,
                    role: widget.role,
                  )));
    } else if (otpStatus == 'not_valid_phone') {
      setState(() {
        _isError = true;
        _loading = false;
        _message = 'Please enter a valid phone number';
      });
    } else {
      setState(() {
        _isError = true;
        _loading = false;
        _message = 'Something went wrong, please try again';
      });
    }
  }

  Widget _buildPhoneInput() {
    return TextFormField(
      autofocus: true,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter your phone number';
        } else if (value.length < 10) {
          return 'Please enter a valid phone number';
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Mobile Number',
          hintStyle: kSecondaryTextStyle,
          prefixStyle: TextStyle(color: Colors.black),
          prefix: Text('+91 ', style: kInputTextStyle)),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        setState(() {
          phoneNumber = value;
        });
      },
    );
  }

  Widget _buildSubmitButton() {
    return LargeButton(
      text: 'SEND OTP',
      onPressed: () {
        if (_otpFormKey.currentState.validate()) {
          _otpFormKey.currentState.save();
          _sendOtp();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _otpFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoginScreenHeader(joinAs: widget.role ?? ''),
                  SizedBox(height: 30.0),
                  // INPUT Number
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: pWidth * 0.7,
                        child: _buildPhoneInput(),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.0),
                  // INPUT Button
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: pWidth * 0.2),
                    child: _buildSubmitButton(),
                  ),
                  SizedBox(height: 20.0),
                  ShowMessage(
                    message: _message,
                    isError: _isError,
                  ),
                  SizedBox(height: 20.0),
                  // Social login

//                  Row(
//                    crossAxisAlignment: CrossAxisAlignment.center,
//                    mainAxisAlignment: MainAxisAlignment.center,
//                    children: [
//                      Text(
//                        'Not a member?',
//                        style: kHeadTextStyle,
//                      ),
//                      SizedBox(width: 10.0),
//                      GestureDetector(
//                        onTap: () {
//                          print('Register screen');
//                        },
//                        child: Text(
//                          'REGISTER',
//                          style: kLinkStyle,
//                        ),
//                      ),
//                    ],
//                  ),
//                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
