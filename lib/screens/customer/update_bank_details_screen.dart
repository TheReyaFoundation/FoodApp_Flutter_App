import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/banks.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

class UpdateBankDetailsScreen extends StatefulWidget {
  UpdateBankDetailsScreen({this.userData});

  final Map userData;

  @override
  _UpdateBankDetailsScreenState createState() =>
      _UpdateBankDetailsScreenState();
}

class _UpdateBankDetailsScreenState extends State<UpdateBankDetailsScreen> {
  final _bankFormKey = GlobalKey<FormState>();
  bool _loading = false;
  String _bankName;
  String _accountNumber;
  String _IFSCCode;
  String _message;

  Widget _buildSelectBankInput() {
    return ButtonTheme(
      child: DropdownButton(
        hint: Text('Select Bank'),
        underline: Divider(
          height: 0.0,
          thickness: 1.0,
          color: Colors.black38,
        ),
        isExpanded: true,
        style: TextStyle(
            fontFamily: 'Calibre', fontSize: 20.0, color: Colors.black),
        value: _bankName,
        onChanged: (value) {
          setState(() {
            _bankName = value;
            print(_bankName);
          });
        },
        items: List.generate(
          kBankList.length,
          (index) => DropdownMenuItem<String>(
            value: kBankList[index],
            child: Text(
              '''${kBankList[index]}''',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountNumber() {
    return TextFormField(
      obscureText: true,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter account number';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Account Number", hintTextStr: "Account Number"),
      keyboardType: TextInputType.number,
      onChanged: (value) {
        setState(() {
          _accountNumber = value;
        });
      },
      onSaved: (value) {
        setState(() {
          _accountNumber = value;
        });
      },
    );
  }

  Widget _buildConfirmAccountNumber() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (_accountNumber != null) {
          if (value.isEmpty) {
            return 'Please confirm account number';
          }
          if (value != _accountNumber) {
            return 'Account number does not match';
          }
          return null;
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Confirm Account Number",
          hintTextStr: "Confirm Account Number"),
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
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter a valid IFSC code';
        }
        return null;
      },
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
        FocusScope.of(context).unfocus();
        if (_bankFormKey.currentState.validate()) {
          _bankFormKey.currentState.save();

          if (_bankName != null) {
            Map putBody = {
              'bankname': _bankName,
              'accountNumber': _accountNumber,
              'ifsc_code': _IFSCCode,
            };
            setState(() {
              _loading = true;
            });
            bool updateCustomerBank =
                await UserAccount().updateCustomerBank(putBody);
            if (updateCustomerBank) {
              setState(() {
                _loading = false;
              });
              Navigator.pop(context);
              Toast.show('Bank Details Updated Successfully'.tr(), context,
                  duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
            } else {
              setState(() {
                _loading = false;
              });
              Toast.show('Something went wrong, please try again'.tr(), context,
                  duration: Toast.LENGTH_LONG);
            }
          } else {
            Toast.show('Please select a bank name', context,
                duration: Toast.LENGTH_LONG);
          }
        }
      },
      text: 'SUBMIT',
    );
  }

  @override
  Widget build(BuildContext context) {
    final double pWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Update Bank Details'.tr(),
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  width: double.infinity,
                  child: Form(
                    key: _bankFormKey,
                    child: Column(
                      children: [
                        _buildSelectBankInput(),
                        SizedBox(height: 25.0),
                        _buildAccountNumber(),
                        SizedBox(height: 25.0),
                        _buildConfirmAccountNumber(),
                        SizedBox(height: 25.0),
                        _buildIFSCCodeInput(),
                        // SizedBox(height: 30.0),
                        // bank submit button
                        // _buildSubmitButton(),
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
            ),
            SizedBox(height: 5.0),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  _buildSubmitButton(),
                  SizedBox(width: 5.0),
                ],
              ),
            ),
            SizedBox(height: 15.0),
          ],
        ),
      ),
    );
  }
}
