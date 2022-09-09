import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../components/large_button.dart';
import '../../components/show_message.dart';
import '../../services/user_account.dart';
import '../../utilities/banks.dart';
import '../../utilities/input_decoration_style.dart';

class UpdateBankDetailsScreen extends StatefulWidget {
  const UpdateBankDetailsScreen({required this.userData});

  final Map userData;

  @override
  _UpdateBankDetailsScreenState createState() =>
      _UpdateBankDetailsScreenState();
}

class _UpdateBankDetailsScreenState extends State<UpdateBankDetailsScreen> {
  final _bankFormKey = GlobalKey<FormState>();
  bool _loading = false;
  String _bankName = 'Allahabad Bank';
  String _accountNumber = '';
  String _IFSCCode = '';
  final String _message = '';
  String noBankFound = 'No banks found';

  @override
  initState() {
    super.initState();
    // // print(widget.userData['bankname']);
    if (widget.userData['bankname'] != '' &&
        widget.userData['bankname'] != null) {
      _bankName = kBankList.where((element) {
        if (widget.userData['bankname'] != null) {
          return element.contains(widget.userData['bankname']);
        } else {
          return false;
        }
      }).toList()[0];
    }
  }

  Widget _buildSelectBankInput(ThemeData theme) {
    // // // print("mapdata ${widget.userData}");
    return ButtonTheme(
      child: DropdownButton(
        hint: const Text('Select Bank'),
        underline: const Divider(
          height: 0.0,
          thickness: 1.0,
          color: Colors.black38,
        ),
        isExpanded: true,
        style: theme.textTheme.bodyText1,
        value: _bankName,
        onChanged: (value) {
          setState(() {
            _bankName = value.toString();
            // // // print(_bankName);
          });
        },
        items: List.generate(
          kBankList.length,
          (index) => DropdownMenuItem<String>(
            value: kBankList[index],
            child: Text(
              kBankList[index],
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountNumber(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData['accountNumber'],
      // obscureText: true,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter a bank account number';
          } else if (value == widget.userData['accountNumber']) {
            return 'Please enter a different account number';
          }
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
        if (value != null) {
          setState(() {
            _accountNumber = value;
          });
        }
      },
    );
  }

  Widget _buildConfirmAccountNumber(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please confirm account number';
          }
          if (value != _accountNumber) {
            return 'Account number does not match';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Confirm Account Number",
          hintTextStr: "Confirm Account Number"),
      keyboardType: TextInputType.number,
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _accountNumber = value;
          });
        }
      },
    );
  }

  Widget _buildIFSCCodeInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      initialValue: widget.userData['ifsc_code'],
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter an IFSC code';
          } else if (value.length < 5) {
            return 'Please enter a valid IFSC code';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "IFSC Code",
        hintTextStr: "IFSC Code",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _IFSCCode = value;
          });
        }
      },
    );
  }

  Widget _buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        FocusScope.of(context).unfocus();
        if (_bankFormKey.currentState!.validate()) {
          _bankFormKey.currentState?.save();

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
              Fluttertoast.showToast(
                  msg: 'Bank Details Updated Successfully'.tr(),
                  toastLength: Toast.LENGTH_LONG,
                  backgroundColor: Colors.green);
            } else {
              setState(() {
                _loading = false;
              });
              Fluttertoast.showToast(
                  msg: 'Something went wrong, please try again'.tr(),
                  toastLength: Toast.LENGTH_LONG);
            }
          } else {
            Fluttertoast.showToast(
                msg: 'Please select a bank name',
                toastLength: Toast.LENGTH_LONG);
          }
        }
      },
      text: 'SUBMIT',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Update Bank Details'.tr(),
        ),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 20.0),
                  width: double.infinity,
                  child: Form(
                    key: _bankFormKey,
                    child: Column(
                      children: [
                        (_bankName == null || _bankName.isEmpty)
                            ? Container()
                            : _buildSelectBankInput(theme),
                        const SizedBox(height: 25.0),
                        _buildAccountNumber(theme),
                        const SizedBox(height: 25.0),
                        _buildConfirmAccountNumber(theme),
                        const SizedBox(height: 25.0),
                        _buildIFSCCodeInput(theme),
                        const SizedBox(height: 20.0),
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
            const SizedBox(height: 5.0),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  _buildSubmitButton(),
                  const SizedBox(width: 5.0),
                ],
              ),
            ),
            const SizedBox(height: 15.0),
          ],
        ),
      ),
    );
  }
}
