import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/banks.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chef_more_screen.dart';

class ChefUpdateBankForm extends StatefulWidget {
  ChefUpdateBankForm({@required this.tabController, @required this.userData});

  final TabController tabController;
  final User userData;

  @override
  _ChefUpdateBankFormState createState() => _ChefUpdateBankFormState();
}

class _ChefUpdateBankFormState extends State<ChefUpdateBankForm> {
  final _bankFormKey = GlobalKey<FormState>();
  bool _loading = false;
  bool isCompleted;
  String _bankName;
  String _accountNumber;
  String _IFSCCode;
  String _message;

  initState() {
    super.initState();
    _bankName = widget.userData.bankname;
  }

  Widget _buildSelectBankInput() {
    return ButtonTheme(
      child: DropdownButton(
        hint: Text('Select Bank'),
        isExpanded: true,
        style: TextStyle(
            fontFamily: 'Calibre', fontSize: 20.0, color: Colors.black),
        value: _bankName ??
            kBankList
                .where((element) => element.contains(widget.userData.bankname))
                .toList()[0],
        onChanged: (value) {
          setState(() {
            _bankName = value;
          });
        },
        items: widget.userData.userStatus == 'InActive'
            ? List.generate(
                kBankList.length,
                (index) => DropdownMenuItem<String>(
                  value: kBankList[index],
                  child: Text(
                    '''${kBankList[index]}''',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  // Widget _buildSelectBankInput() {
  //   return TextFormField(
  //     initialValue: widget.userData.bankname,
  //     style: kInputTextStyle,
  //     decoration: InputStyle.textFieldStyle(
  //         labelTextStr: "Select Bank", hintTextStr: "Select Bank"),
  //     onSaved: (value) {
  //       setState(() {
  //         _bankName = value;
  //       });
  //     },
  //   );
  // }

  Widget _buildAccountNumber() {
    return TextFormField(
      readOnly: widget.userData.userStatus == 'Active' ? true : false,
      initialValue: widget.userData.accountNumber,
      style: kInputTextStyle,
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Account Number", hintTextStr: "Account Number"),
      keyboardType: TextInputType.number,
      onSaved: (value) {
        setState(() {
          _accountNumber = value;
        });
      },
    );
  }

  Widget _buildIFSCCodeInput() {
    return TextFormField(
      readOnly: widget.userData.userStatus == 'Active' ? true : false,
      initialValue: widget.userData.ifscCode,
      style: kInputTextStyle,
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "IFSC Code",
        hintTextStr: "IFSC Code",
      ),
      onSaved: (value) {
        setState(() {
          _IFSCCode = value;
        });
      },
    );
  }

  Widget _buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_bankFormKey.currentState.validate()) {
          _bankFormKey.currentState.save();

          SharedPreferences prefs = await SharedPreferences.getInstance();
          Map userUpdateBank = {
            'bankname': _bankName,
            'accountNumber': _accountNumber,
            'ifsc_code': _IFSCCode,
          };
          prefs.setString('userUpdateBank', jsonEncode(userUpdateBank));
          _updateChef();
        }
      },
      text: 'SUBMIT',
    );
  }

  _updateChef() async {
    setState(() {
      _loading = true;
    });
    var chefUpdate = await UserAccount().update(widget.userData.userId);
    setState(() {
      _loading = false;
    });
    if (chefUpdate == true) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
      print('Something went wrong, please try again');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          width: double.infinity,
          child: Form(
            key: _bankFormKey,
            child: Column(
              children: [
                _buildSelectBankInput(),
                SizedBox(height: 25.0),
                _buildAccountNumber(),
                SizedBox(height: 25.0),
                _buildIFSCCodeInput(),
                SizedBox(height: 30.0),
                // bank submit button
                _buildSubmitButton(),
                SizedBox(height: 20.0),
                ShowMessage(
                  message: _message,
                  isError: true,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
