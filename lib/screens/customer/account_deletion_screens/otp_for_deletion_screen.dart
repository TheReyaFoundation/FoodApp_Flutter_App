import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:foodapp/classes/custom_snack_bar.dart';
import 'package:foodapp/components/large_button.dart';
import 'package:foodapp/components/show_message.dart';
import 'package:foodapp/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp/utilities/constants.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class OTPForDeletionScreen extends StatefulWidget {
  const OTPForDeletionScreen({required this.phoneNumber, required this.userId});

  final String phoneNumber;
  final String userId;

  @override
  _OTPForDeletionScreenState createState() => _OTPForDeletionScreenState();
}

class _OTPForDeletionScreenState extends State<OTPForDeletionScreen> with CodeAutoFill {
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

  Future<String>_verifyOtp() async {
    String url = kApiBaseUrl+"/user/verifyDisable";
    Map postBody = {
      "phoneNumber": widget.phoneNumber,
      "otpValue": _otp,
      "appId":"food",
      "userId": widget.userId
    };
    // print("url $url");
    // print("phone ${widget.phoneNumber}");
    // print("reciever ${widget.userId}");
    try {
    http.Response response = await http
        .post(Uri.parse(url), body: jsonEncode(postBody), headers: kApiHeaders)
        .timeout(const Duration(seconds: 30));
    // print("response of verifying the otp" + response.body);
    // print(response.statusCode);
    Map responseBody = jsonDecode(response.body);
    if(response.statusCode==200 && responseBody["message"]=="User Deleted"){
      return "true";
    }else{
      return responseBody["message"];
    }
    } on TimeoutException {
      return "TimeOut";
    } on SocketException {
      // print('Socket Error:');
      return "Socket Error";
    } on Error {
      // print('General Error:');
      return "General Error";
    }
  }

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('userPhone');
    prefs.remove('customerId');
    prefs.remove('customerPhone');
    prefs.remove('customerEmail');

    Navigator.pushNamedAndRemoveUntil(
        context, SelectRoleScreen.id, (route) => false);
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
        _loading = true;
      });
      String msg = await _verifyOtp();
      if(msg=="true"){
        setState(() {
          _loading = false;
        });
        CustomSnackBar.showSnackBar(text: "User Deleted Successfully", isError: false, context: context);
        Future.delayed(const Duration(seconds: 2), () {
          _logOut(context);
        });
      }else{
        setState(() {
          _loading = false;
        });
        CustomSnackBar.showSnackBar(text:msg, isError: true, context: context);
      }
    }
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
                        '${"Please enter OTP, you have received on".tr()}\n ${widget.phoneNumber} to cotinue',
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
                        text: 'Verify',
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    ShowMessage(message: _message, isError: _isError),
                    const SizedBox(height: 20.0),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.center,
                    //   children: <Widget>[
                    //     Text(
                    //       'Didn\'t get OTP?'.tr(),
                    //       style: theme.textTheme.bodyText1,
                    //     ),
                    //     const SizedBox(width: 10.0),
                    //     GestureDetector(
                    //       onTap: () {
                    //         if (_otpResent != true) {
                    //           resendOtp();
                    //         }
                    //       },
                    //       child: Text(
                    //         'RESEND'.tr(),
                    //         style: _otpResent
                    //             ? theme.textTheme.bodyText2
                    //             : theme.textTheme.bodyText1!
                    //                 .copyWith(color: Theme.of(context).primaryColor),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 10.0),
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
