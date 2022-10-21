import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:foodapp/classes/custom_snack_bar.dart';
import 'package:foodapp/models/user_model.dart';
import 'package:foodapp/screens/customer/account_deletion_screens/otp_for_deletion_screen.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:foodapp/screens/customer/account_deletion_screens/account_deletion_explanation.dart';
import 'package:foodapp/screens/customer/account_deletion_screens/account_deletion_final_form.dart';
import 'package:foodapp/screens/customer/account_deletion_screens/reason_radios.dart';
import 'package:foodapp/utilities/constants.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key, required this.userData,});
  final User userData;
  
  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  bool loading = false;
  int currentPageNo = 0;
  PageController pageController = PageController();
  String selectedReason = '';
  String enteredExplanation = '';
  bool callingApi = false;
  late List<Widget> _pageViewList;

  reasonCallback(String reason) {
    selectedReason = reason;
  }

  explanationCallback(String explanation) {
    enteredExplanation = explanation;
  }

  Future<String> sendOtp({required String userId, required String phoneNumber, required String name}) async {
    String url = kApiBaseUrl+"/user/disable/${userId}";
    Map postBody = {
      "phoneNumber": phoneNumber,
      "reciever": name
    };
    // print("url $url");
    // print("phone $phoneNumber");
    // print("reciever $name");
    try {
    http.Response response = await http
        .post(Uri.parse(url), body: jsonEncode(postBody), headers: kApiHeaders)
        .timeout(const Duration(seconds: 30));
    // print("response of otp confirmation for account deletion" + response.body);
    // print(response.statusCode);
    Map responseBody = jsonDecode(response.body);
    if(response.statusCode==200 && responseBody["message"]=="OTP Sent"){
      return "true";
    }else{
      return responseBody["message"];
    }
    } on TimeoutException {
      return "TimeoutException";
    } on SocketException {
      // print('Socket Error:');
      return "Socket Error";
    } on Error {
      // print('General Error:');
      return "General Error:";
    }
  }

  finalFormCallback() async {
    setState(() {
      loading = true;
    });
    String msg = await sendOtp(userId: widget.userData.userId, phoneNumber: widget.userData.phoneNumber, name: widget.userData.fullName);
    if(msg == "true"){
      setState(() {
      loading = false;
    });
      Navigator.push(context, CupertinoPageRoute(builder: (context){
        return OTPForDeletionScreen(phoneNumber: widget.userData.phoneNumber, userId: widget.userData.userId);
      }));
    }else{
      setState(() {
      loading = false;
    });
      CustomSnackBar.showSnackBar(text: msg, isError: true, context: context);
    }

  }

  @override
  void initState() {
    _pageViewList = <Widget>[
      ReasonRadios(
        pageController: pageController,
        reasonCallback: reasonCallback,
      ),
      AccountDeletionExplaination(
        pageController: pageController,
        explainationCallback: explanationCallback,
      ),
      AccountDeletionFinalForm(
        pageController: pageController,
        finalFormCallback: finalFormCallback,
      )
    ];
    super.initState();
  }
  

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
    inAsyncCall: loading, 
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Delete Profile'),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        alignment: Alignment.topCenter,
        color: Colors.white,
        child: SingleChildScrollView(
          child:  SizedBox(
                        height: MediaQuery.of(context).size.height * .85,
                        width: MediaQuery.of(context).size.width,
                        child: PageView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: _pageViewList,
                          scrollDirection: Axis.horizontal,
                          controller: pageController,
                          onPageChanged: (value) {
                            setState(() {
                              currentPageNo = value;
                            });
                          },
                        ),
                      ),
        ),
      ),
    ),
    );
  }
}