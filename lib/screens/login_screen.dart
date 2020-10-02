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
  FocusNode myFocusNode;
  bool _loading = false;
  final GlobalKey<FormState> _otpFormKey = GlobalKey<FormState>();

  String phoneNumber;
  String _message;
  bool _isError;

  initState() {
    super.initState();
    myFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(myFocusNode);
    });
  }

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
      focusNode: myFocusNode,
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
  void dispose() {
    // Clean up the focus node when the Form is disposed.
    myFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Form(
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
                                width: constraints.maxWidth > 700
                                    ? 400
                                    : pWidth * 0.7,
                                child: _buildPhoneInput(),
                              ),
                            ],
                          ),
                          SizedBox(height: 30.0),
                          // INPUT Button
                          Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: constraints.maxWidth > 700
                                    ? pWidth * 0.4
                                    : pWidth * 0.2),
                            child: _buildSubmitButton(),
                          ),

                          SizedBox(height: 20.0),
                          ShowMessage(
                            message: _message,
                            isError: _isError,
                          ),
                          SizedBox(height: 20.0),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
