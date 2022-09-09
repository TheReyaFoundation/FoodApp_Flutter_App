import 'package:easy_localization/easy_localization.dart';
import 'package:fl_country_code_picker/fl_country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../classes/custom_snack_bar.dart';
import '../components/large_button.dart';
import '../components/login_screen_header.dart';
import '../components/show_message.dart';
import '../services/otp.dart';
import '../utilities/shared_pref/shared_pref_util.dart';
import 'otp_screen/otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.role});
  final String role;
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late FocusNode myFocusNode;
  bool _loading = false;
  final GlobalKey<FormState> _otpFormKey = GlobalKey<FormState>();

  String phoneNumber = '';
  String _message = '';
  bool _isError = false;
  String _selectedPhoneCode = '+91';
  final countryPicker =
      const FlCountryCodePicker(filteredCountries: ['US', 'CA', 'IN']);

  @override
  initState() {
    super.initState();
    myFocusNode = FocusNode();
    //This for keypad to focus on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(myFocusNode);
    });
  }

  //this sends otp
  _sendOtp() async {
    setState(() {
      _loading = true;
    });
    //this will fetch the app signature for auto otp read
    final appSignature = await SmsAutoFill().getAppSignature;
    Otp otp = Otp(phoneNumber, appSignature);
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
              builder: (context) =>
                  OTPScreen(phoneNumber: phoneNumber, role: widget.role)));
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

  Widget _buildPhoneInput(ThemeData theme) {
    return TextFormField(
      focusNode: myFocusNode,
      style: theme.textTheme.bodyText1,
      decoration: InputDecoration(
        hintText: 'Mobile Number'.tr(),
        hintStyle: theme.textTheme.bodyText2,
      ),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        // // // print(value);
        if (value != null) {
          setState(() {
            phoneNumber = _selectedPhoneCode + value;
          });
        }
      },
    );
  }

  Widget _buildSubmitButton(context) {
    return LargeButton(
      text: 'SEND OTP'.tr(),
      onPressed: () {
        if (_otpFormKey.currentState!.validate()) {
          _otpFormKey.currentState?.save();
          if (phoneNumber.length < 12) {
            CustomSnackBar.showSnackBar(
                context: context,
                isError: true,
                text: 'Please enter a valid phone number'.tr());
          } else if (phoneNumber.length > 16) {
            CustomSnackBar.showSnackBar(
                context: context,
                isError: true,
                text: 'Please enter a valid phone number'.tr());
          } else {
            PreferenceUtils.setString('countryPhoneCode', _selectedPhoneCode);
            _sendOtp();
          }
        }
      },
    );
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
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
                          LoginScreenHeader(joinAs: widget.role),
                          SizedBox(height: screenSize.width * 0.08),
                          // INPUT Number
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: screenSize.width * 0.7,
                                child: Row(
                                  children: [
                                    // Expanded(
                                    //   child: DropdownButtonFormField(
                                    //     value: _selectedPhoneCode,
                                    //     onChanged: (value) async {
                                    //       _selectedPhoneCode = value;
                                    //     },
                                    //     items: countryPhoneCodes
                                    //         .map(
                                    //           (phoneCode) => DropdownMenuItem(
                                    //             value: phoneCode,
                                    //             child: Text(phoneCode,
                                    //                 style: theme
                                    //                     .textTheme.bodyText1),
                                    //           ),
                                    //         )
                                    //         .toList(),
                                    //   ),
                                    // ),
                                    // Expanded(
                                    //   child: CountryCodePicker(
                                    //     onChanged: (value) {
                                    // setState(() {
                                    //   _selectedPhoneCode =
                                    //       value.toString();
                                    // });
                                    //     },
                                    //     initialSelection: 'IN',
                                    //     favorite: ['+91', 'IN'],
                                    //     countryFilter: ['IN', 'CA', 'US'],
                                    //     showCountryOnly: false,
                                    //     showDropDownButton: true,
                                    //     enabled: true,
                                    //     hideMainText: true,
                                    //   ),
                                    // ),
                                    GestureDetector(
                                      onTap: () async {
                                        final code =
                                            await countryPicker.showPicker(
                                          context: context,
                                        );
                                        if (code != null) {
                                          // // print(code.toString());
                                          setState(() {
                                            _selectedPhoneCode =
                                                code.dialCode.toString();
                                          });
                                        }
                                      },
                                      child: Container(
                                        height: 45.0,
                                        // width: 50.0,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0, vertical: 8.0),
                                        // margin: const EdgeInsets.symmetric(horizontal: 8.0),
                                        decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            border: Border.all(
                                                color: Colors.grey.shade200),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(10.0))),
                                        child: Center(
                                          child: Text(_selectedPhoneCode,
                                              style: const TextStyle(
                                                  color: Colors.black38)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10.0),
                                    Expanded(
                                      flex: 3,
                                      child: _buildPhoneInput(theme),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenSize.width * 0.08),
                          // INPUT Button
                          Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: screenSize.width * 0.2),
                            child: _buildSubmitButton(context),
                          ),
                          SizedBox(height: screenSize.width * 0.07),
                          ShowMessage(message: _message, isError: _isError),
                          SizedBox(height: screenSize.width * 0.07),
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
