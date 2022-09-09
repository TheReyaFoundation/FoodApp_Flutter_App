import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../components/large_button.dart';
import '../../../models/user_model.dart';
import '../../../services/user_account.dart';
import '../../../utilities/input_decoration_style.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';

class ChefUpdateAddressForm extends StatefulWidget {
  const ChefUpdateAddressForm(
      {super.key, required this.tabController, required this.userData});

  final TabController tabController;
  final User userData;

  @override
  State<ChefUpdateAddressForm> createState() => _ChefUpdateAddressFormState();
}

class _ChefUpdateAddressFormState extends State<ChefUpdateAddressForm> {
  final _addressFormKey = GlobalKey<FormState>();
  late bool isCompleted;
  String _address = '';
  String _country = '';
  String _street = '';
  String _pinCode = '';
  String _state = '';
  bool _loading = false;

  @override
  initState() {
    super.initState();
    _country = widget.userData.country;
  }

  Widget buildAddressInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.address,
      style: theme.textTheme.bodyText1,
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Address",
        hintTextStr: "Address",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _address = value;
          });
        }
      },
    );
  }

  Widget buildStreetInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.street,
      style: theme.textTheme.bodyText1,
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Street",
        hintTextStr: "Street",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _street = value;
          });
        }
      },
    );
  }

  Widget buildStateInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.userState,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your state name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "State".tr(),
        hintTextStr: "State",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _state = value;
          });
        }
      },
    );
  }

  Widget buildCountryInput(ThemeData theme) {
    return TextFormField(
      readOnly: true,
      initialValue: widget.userData.country,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your country name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Country".tr(),
        hintTextStr: "Country".tr(),
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _country = value;
          });
        }
      },
    );
  }

  Widget buildPinCodeInput(ThemeData theme) {
    return TextFormField(
      maxLength: 6,
      initialValue: widget.userData.pincode,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isNotEmpty) {
            if (value.length < 5 || value.length > 6) {
              return 'Please enter a valid pincode';
            }
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Pin",
        hintTextStr: "Pin",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _pinCode = value;
          });
        }
      },
    );
  }

  Widget submitButton() {
    return LargeButton(
      onPressed: () async {
        // // // print('update address');
        if (_addressFormKey.currentState!.validate()) {
          _addressFormKey.currentState?.save();
          Map userUpdateAddress = {
            'address': _address,
            'country': _country,
            'street': _street,
            'pin': _pinCode,
            "userState": _state,
          };

          //this address is then accessed in the updateAddress server call
          PreferenceUtils.setString(
              'userUpdateAddress', jsonEncode(userUpdateAddress));
          _updateAddress();
        }
      },
      text: 'SUBMIT'.tr(),
    );
  }

  void _updateAddress() async {
    setState(() {
      _loading = true;
    });
    var chefUpdate = await UserAccount().updateAddress();
    setState(() {
      _loading = false;
    });
    if (chefUpdate == true) {
      Fluttertoast.showToast(
          msg: 'Address Updated Successfully'.tr(),
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.green);
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(
        msg: 'Something went wrong, please check the forms & try again'.tr(),
      );
    }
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
            key: _addressFormKey,
            child: Column(
              children: [
                buildAddressInput(theme),
                const SizedBox(height: 25.0),
                buildStreetInput(theme),
                const SizedBox(height: 25.0),
                buildPinCodeInput(theme),
                const SizedBox(height: 10.0),
                buildStateInput(theme),
                const SizedBox(height: 25.0),
                buildCountryInput(theme),
                const SizedBox(height: 30.0),
                submitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
