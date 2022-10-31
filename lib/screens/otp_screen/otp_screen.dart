import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
// import 'package:logger/logger.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../components/large_button.dart';
import '../../components/show_message.dart';
import '../../models/user_model.dart';
import '../../services/auth.dart';
import '../../services/otp.dart';
import '../../utilities/constants.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../chef/chef_main_screen.dart';
import '../chef/join_screens/chef_join_screen.dart';
import '../customer/customer_join_screen.dart';
import '../customer/customer_main_screen.dart';
import '../select_role_screen/select_role_screen.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({required this.phoneNumber, required this.role});

  final String phoneNumber;
  final String role;

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with CodeAutoFill {
  //error messages
  String _message = '';
  bool _isError = false;
  //check if otp was resent
  bool _otpResent = false;
  //save entered otp here
  String _otp = '';
  //Load page while working
  bool _loading = false;

  @override
  void codeUpdated() {
    setState(() {
      _otp = code!;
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
      // Logger().e("user user does not exists");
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
      // Logger().e("user already exists");
      //if user is registered
      setState(() {
        _loading = false;
      });

      //if registered and role is chef redirect to chef home screen
      if (widget.role.toLowerCase() == 'chef') {
        //if user type is only consumer then migrate the user to provider_consumer
        if (response['User']['userType'] == 'consumer') {
          // Logger().e("response['User']['userType'] ${response['User']['userType']}");
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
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

          Navigator.pushNamed(context, ChefMainScreen.id);
        }
      }
      //if registered and role is customer redirect to customer home screen
      if (widget.role.toLowerCase() == 'customer') {
        var userData = response['User'];
        //save the user phone and id to the phone for faster login
        PreferenceUtils.setString('customerPhone', userData['phoneNumber']);
        PreferenceUtils.setString('customerId', userData['userId']);
        PreferenceUtils.setString('customerEmail', userData['email']);

        Navigator.pushNamed(context, CustomerMainScreen.id);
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
    await otp.sendOtp();
    setState(() {
      _otp = "";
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
        title: const Text('Verification').tr(),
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
                        '${"Please enter OTP, you have received on".tr()}\n ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyText2,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.03),
                    SizedBox(
                      width: screenSize.width * 0.7,
                      child: PinFieldAutoFill(
                        codeLength: 4,
                        currentCode: _otp,
                        decoration: BoxLooseDecoration(
                            strokeColorBuilder: PinListenColorBuilder(
                                Colors.green, Colors.cyan)),
                        onCodeChanged: (value) {
                          if(value!=null){
                            if (value.length == 4) {
                            FocusScope.of(context).requestFocus(FocusNode());
                          }
                          _otp = value;
                          }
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
                    const SizedBox(height: 20.0),
                    ShowMessage(message: _message, isError: _isError),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Didn\'t get OTP?'.tr(),
                          style: theme.textTheme.bodyText1,
                        ),
                        const SizedBox(width: 10.0),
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
                                : theme.textTheme.bodyText1!
                                    .copyWith(color: kChefPrimaryColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10.0),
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
