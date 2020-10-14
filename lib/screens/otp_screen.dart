import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'package:foodapp_master/services/auth.dart';
import 'package:foodapp_master/services/otp.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:otp_text_field/otp_field.dart';
import 'package:otp_text_field/style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'chef/chef_join_screen.dart';
import 'customer/customer_home_screen.dart';
import 'customer/customer_join_screen.dart';
import 'customer/customer_main_screen.dart';

class OTPScreen extends StatefulWidget {
  OTPScreen({@required this.phoneNumber, @required this.role});

  final String phoneNumber;
  final String role;

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with CodeAutoFill {
  //error messages
  String _message = '';
  bool _isError;
  //check if otp was resent
  bool _otpResent = false;
  //save entered otp here
  String _otp;
  //Load page while working
  bool _loading = false;

  @override
  void codeUpdated() {
    setState(() {
      _otp = code;
    });
    _validateOtp();
  }

  @override
  void initState() {
    super.initState();
    listenForCode();
  }

  // void _listenOtp() async {
  //   await SmsAutoFill().listenForCode;
  // }

  //Try to login with phone number and entered otp
  void _tryLogin() async {
    setState(() {
      _loading = true;
    });
    //fetching login information from server
    var response =
        await Auth().login(phoneNumber: widget.phoneNumber, otp: _otp);

    if (response['message'] == 'OTP Not verified') {
      //if otp not verified
      setState(() {
        _message = 'Please enter correct OTP';
        _isError = true;
        _loading = false;
      });
    } else if (response['message'] == 'OTP Expired') {
      //if otp expired
      setState(() {
        _message = 'OTP Expired, click on resend to try again';
        _isError = true;
        _loading = false;
      });
    } else if (response['message'] == 'User does not exists') {
      //if user does not exists
      setState(() {
        _loading = false;
      });
      //if role is chef, redirect to chef register
      if (widget.role.toLowerCase() == 'chef') {
        //required params
        //otp & phoneNumber
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ChefJoinScreen(
                      phoneNumber: widget.phoneNumber,
                      otp: _otp,
                    )));
      }
      //if role is customer, redirect to customer register
      if (widget.role.toLowerCase() == 'customer') {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => CustomerJoinScreen(
                      phoneNumber: widget.phoneNumber,
                      otp: _otp,
                    )));
      }
    } else if (response['user'] != '') {
      //if user is registered
      setState(() {
        _loading = false;
      });

      //if registered and role is chef redirect to chef home screen
      if (widget.role.toLowerCase() == 'chef') {
        //if user type is only consumer then migrate the user to provider_consumer
        if (response['User']['userType'] == 'consumer') {
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (context) => ChefJoinScreen(
                        phoneNumber: widget.phoneNumber,
                        otp: _otp,
                        isCustomer: true,
                      )),
              ModalRoute.withName('/'));
        } else {
          var userData = User.fromJson(response['User']);
          //save the user phone and id to the phone for faster login
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('userPhone', userData.phoneNumber);
          prefs.setString('userId', userData.userId);
          prefs.setString('userEmail', userData.email);
          prefs.setString('customerPhone', userData.phoneNumber);
          prefs.setString('customerId', userData.userId);
          prefs.setString('customerEmail', userData.email);

          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ChefHomeScreen()),
          );
        }
      }
      //if registered and role is customer redirect to customer home screen
      if (widget.role.toLowerCase() == 'customer') {
        var userData = response['User'];
        //save the user phone and id to the phone for faster login
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('customerPhone', userData['phoneNumber']);
        prefs.setString('customerId', userData['userId']);
        prefs.setString('customerEmail', userData['email']);

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CustomerMainScreen()),
        );
      }
    } else {
      //show error message
      setState(() {
        _loading = false;
        _isError = true;
        _message = 'Something went wrong, please try again';
      });
    }
  }

//checks whether the otp form is not empty
  void _validateOtp() async {
    if (_otp == null) {
      setState(() {
        _isError = true;
        _message = 'Please enter the OTP';
      });
    } else {
      setState(() {
        _message = '';
      });
      _tryLogin();
    }
  }

//resend otp
  void resendOtp() async {
    final appSignature = await SmsAutoFill().getAppSignature;
    Otp otp = Otp(widget.phoneNumber, appSignature);
    var responseData = await otp.sendOtp();
    setState(() {
      _otpResent = true;
      _isError = false;
      _message = 'OTP was sent successfully';
    });
  }

  @override
  void dispose() {
    super.dispose();
    cancel();
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Verification'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ModalProgressHUD(
            inAsyncCall: _loading,
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 20.0),
                      child: Text(
                        'Please enter OTP, you have received on\n ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: kSecondaryTextStyle,
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Container(
                      width: constraints.maxWidth > 700
                          ? pWidth * 0.4
                          : pWidth * 0.7,
                      child: PinFieldAutoFill(
                        codeLength: 4,
                        currentCode: _otp,
                        decoration: BoxLooseDecoration(
                            strokeColorBuilder: PinListenColorBuilder(
                                Colors.green, Colors.cyan)),
                        onCodeChanged: (value) {
                          if (value.length == 4) {
                            FocusScope.of(context).requestFocus(FocusNode());
                          }
                          _otp = value;
                        },
                      ),
                    ),
                    // OTPTextField(
                    //   length: 4,
                    //   width: constraints.maxWidth > 700
                    //       ? pWidth * 0.4
                    //       : pWidth * 0.7,
                    //   fieldWidth: constraints.maxWidth > 700
                    //       ? pWidth * 0.07
                    //       : pWidth * 0.15,
                    //   style: TextStyle(fontSize: 17),
                    //   textFieldAlignment: MainAxisAlignment.spaceAround,
                    //   fieldStyle: FieldStyle.box,
                    //   onCompleted: (pin) {
                    //     this.setState(() {
                    //       _otp = pin;
                    //     });
                    //   },
                    // ),
                    SizedBox(height: 35.0),
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: constraints.maxWidth > 700
                              ? pWidth * 0.4
                              : pWidth * 0.2),
                      child: LargeButton(
                        onPressed: () {
                          _validateOtp();
                        },
                        text: 'LOGIN',
                      ),
                    ),
                    SizedBox(height: 20.0),
                    ShowMessage(
                      message: _message,
                      isError: _isError,
                    ),
                    SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Didn\'t get OTP?',
                          style: kBodyTextStyle,
                        ),
                        SizedBox(width: 10.0),
                        GestureDetector(
                          onTap: () {
                            if (_otpResent != true) {
                              resendOtp();
                            }
                          },
                          child: Text(
                            'RESEND',
                            style: _otpResent
                                ? TextStyle(
                                    color: Colors.grey,
                                    fontSize: 17.0,
                                    fontFamily: 'Calibre')
                                : kLinkStyle,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.0),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
