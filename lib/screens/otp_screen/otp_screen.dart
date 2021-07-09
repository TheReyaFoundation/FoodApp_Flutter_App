import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/components/large_button.dart';
import 'package:cricview/components/show_message.dart';
import 'package:cricview/models/user_model.dart';
import 'package:cricview/screens/chef/chef_main_screen.dart';
import 'package:cricview/services/auth.dart';
import 'package:cricview/services/otp.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:cricview/screens/chef/join_screens/chef_join_screen.dart';
import '../customer/customer_join_screen.dart';
import '../customer/customer_main_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/screens/select_role_screen/select_role_screen.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class OTPScreen extends StatefulWidget {
  OTPScreen({@required this.phoneNumber, @required this.role});

  final String phoneNumber;
  final String role;

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with CodeAutoFill {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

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

      if (widget.role.toLowerCase() == 'supplier') {
        print('----------------87---------');
        print('${widget.role}');
        PreferenceUtils.setInt("userTypeForRole", userTypeSeller);
      } else {
        PreferenceUtils.setInt("userTypeForRole", userTypeBuyer);
        print('----------------92--------');
        print('${widget.role}');
      }

      //if role is supplier, redirect to supplier register
      if (widget.role.toLowerCase() == 'supplier') {
        //required params
        //otp & phoneNumber
        analytics.logLogin(loginMethod: 'seller_login');
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => ChefJoinScreen(
                      phoneNumber: widget.phoneNumber,
                      otp: _otp,
                    ),settings: RouteSettings(name: 'chef_join_screen')));
      }
      //if role is buyer, redirect to buyer register
      if (widget.role.toLowerCase() == 'buyer') {
        analytics.logLogin(loginMethod: 'buyer_login');

        Navigator.pushReplacement(
            context,
            MaterialPageRoute(settings: RouteSettings(name: 'buyer_join_Screen'),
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

      if (widget.role.toLowerCase() == 'supplier') {
        print('---------------125-----------');
        print('${widget.role}');
        PreferenceUtils.setInt("userTypeForRole", userTypeSeller);
      } else {
        PreferenceUtils.setInt("userTypeForRole", userTypeBuyer);
        print('-----------------130---------');
        print('${widget.role}');
      }

      //if registered and role is supplier redirect to supplier home screen
      if (widget.role.toLowerCase() == 'supplier') {
        print('-----------------136---------');
        //if user type is only consumer then migrate the user to provider_consumer
        if (response['User']['userType'] == 'consumer') {
          print('-----------------139---------');
          analytics.logLogin(loginMethod: 'seller_login');
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(settings: RouteSettings(name: 'seller_join_Screen'),
                  builder: (context) => ChefJoinScreen(
                      phoneNumber: widget.phoneNumber,
                      otp: _otp,
                      isCustomer: true)),
              ModalRoute.withName(SelectRoleScreen.id));
        } else {
          var userData = User.fromJson(response['User']);
          //save the user phone and id to the phone for faster login
          PreferenceUtils.setString('userPhone', userData.phoneNumber);
          PreferenceUtils.setString('userId', userData.userId);
          PreferenceUtils.setString('userEmail', userData.email);

          analytics.logSignUp(signUpMethod: 'supplier_signUp');
          Navigator.pushReplacementNamed(context, ChefMainScreen.id);
        }
      }
      //if registered and role is buyer redirect to buyer home screen
      if (widget.role.toLowerCase() == 'buyer') {
        var userData = response['User'];
        //save the user phone and id to the phone for faster login
        PreferenceUtils.setString('customerPhone', userData['phoneNumber']);
        PreferenceUtils.setString('customerId', userData['userId']);
        PreferenceUtils.setString('customerEmail', userData['email']);
        analytics.logSignUp(signUpMethod: 'buyer_signUp');

        Navigator.pushReplacementNamed(context, CustomerMainScreen.id);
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
    print("****************---------***$appSignature");
    Otp otp = Otp(widget.phoneNumber, appSignature);
    await otp.sendOtp();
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
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Verification').tr(),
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
                        "Please enter OTP, you have received on".tr() +
                            '\n ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyText2,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.03),
                    Container(
                      width: screenSize.width * 0.7,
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
                    SizedBox(height: screenSize.height * 0.05),
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: screenSize.width * 0.2),
                      child: LargeButton(
                        onPressed: () {
                          _validateOtp();
                        },
                        text: 'LOGIN'.tr(),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    ShowMessage(message: _message, isError: _isError),
                    SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Didn\'t get OTP?'.tr(),
                          style: theme.textTheme.bodyText1,
                        ),
                        SizedBox(width: 10.0),
                        GestureDetector(
                          onTap: () {
                            if (_otpResent != true) {
                              resendOtp();
                            }
                          },
                          child: Text(
                            'RESEND'.tr(),
                            style: _otpResent
                                ? theme.textTheme.bodyText2
                                : theme.textTheme.bodyText1
                                    .copyWith(color: kChefPrimaryColor),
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
