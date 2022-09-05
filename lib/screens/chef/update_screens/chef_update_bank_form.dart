import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../../components/large_button.dart';
import '../../../components/show_message.dart';
import '../../../models/user_model.dart';
import '../../../services/user_account.dart';
import '../../../utilities/banks.dart';
import '../../../utilities/input_decoration_style.dart';

class ChefUpdateBankForm extends StatefulWidget {
  const ChefUpdateBankForm(
      {super.key, required this.tabController, required this.userData});

  final TabController tabController;
  final User userData;

  @override
  State<ChefUpdateBankForm> createState() => _ChefUpdateBankFormState();
}

class _ChefUpdateBankFormState extends State<ChefUpdateBankForm> {
  final _bankFormKey = GlobalKey<FormState>();
  bool _loading = false;
  late bool isCompleted;
  String _bankName = 'Allahabad Bank';
  String _accountNumber = '';
  String _IFSCCode = '';
  String _message = '';

  @override
  initState() {
    super.initState();
    if (widget.userData.bankname != '') {
      _bankName = kBankList.where((element) {
        if (widget.userData.bankname != null) {
          return element.contains(widget.userData.bankname);
        } else {
          return false;
        }
      }).toList()[0];
    }
  }

  Widget _buildSelectBankInput(ThemeData theme) {
    return ButtonTheme(
      child: DropdownButton(
        hint: const Text('Select Bank'),
        isExpanded: true,
        style: theme.textTheme.bodyText1,
        value: _bankName,
        onChanged: (value) {
          setState(() {
            _bankName = value.toString();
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
      initialValue: widget.userData.accountNumber,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter a bank account number';
          } else if (value == widget.userData.accountNumber) {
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
          if (_accountNumber != '') {
            if (value.isEmpty) {
              return 'Please confirm account number';
            }
            if (value != _accountNumber) {
              return 'Account number does not match';
            }
            return null;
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
      // readOnly: widget.userData.userStatus == 'Active' ? true : false,
      initialValue: widget.userData.ifscCode,
      style: theme.textTheme.bodyText1,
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

          List<Map> banks = [];

          if (widget.userData.banks != null) {
            if (widget.userData.banks.length > 0) {
              for (var bank in widget.userData.banks) {
                bank['status'] = 'InActive';
                banks.add(bank);
              }
            }
          }
          Map bank = {
            'bankname': _bankName,
            'accountNumber': _accountNumber,
            'ifsc_code': _IFSCCode,
            'status': 'Active',
            'added_on': DateTime.now().toString(),
          };
          banks.add(bank);

          Map putBody = {
            'bankname': _bankName,
            'accountNumber': _accountNumber,
            'ifsc_code': _IFSCCode,
            'banks': banks,
          };
          setState(() {
            _loading = true;
          });
          bool updateBank = await UserAccount().updateBankDetails(putBody);
          setState(() {
            _loading = false;
          });
          if (updateBank == true) {
            Fluttertoast.showToast(
                msg: 'Bank account was updated successfully!'.tr(),
                backgroundColor: Colors.green,
                toastLength: Toast.LENGTH_LONG);
            // ignore: use_build_context_synchronously
            Navigator.pop(context, true);
          } else {
            setState(() {
              _message =
                  'Something went wrong, please check the forms & try again';
            });
          }
        }
      },
      text: 'SUBMIT',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          width: double.infinity,
          child: Form(
            key: _bankFormKey,
            child: Column(
              children: [
                _buildSelectBankInput(theme),
                const SizedBox(height: 25.0),
                _buildAccountNumber(theme),
                const SizedBox(height: 25.0),
                _buildConfirmAccountNumber(theme),
                const SizedBox(height: 25.0),
                _buildIFSCCodeInput(theme),
                const SizedBox(height: 30.0),
                // bank submit button
                _buildSubmitButton(),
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
    );
  }
}
