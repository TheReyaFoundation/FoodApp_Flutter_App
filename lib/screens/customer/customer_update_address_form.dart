import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cricview/components/large_button.dart';
import 'package:cricview/models/user_model.dart';
import 'package:cricview/services/user_account.dart';
import 'package:cricview/utilities/input_decoration_style.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';

class CustomerUpdateAddressForm extends StatefulWidget {
  CustomerUpdateAddressForm(
      {@required this.tabController, @required this.userData});

  final TabController tabController;
  final User userData;

  @override
  _CustomerUpdateAddressFormState createState() => _CustomerUpdateAddressFormState();
}

class _CustomerUpdateAddressFormState extends State<CustomerUpdateAddressForm> {
  final _addressFormKey = GlobalKey<FormState>();
  bool isCompleted;
  String _address;
  String _country;
  String _street;
  String _pinCode;
  String _state;
  bool _loading = false;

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
        setState(() {
          _address = value;
        });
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
        setState(() {
          _street = value;
        });
      },
    );
  }

  Widget buildStateInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.userState,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your state name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "State".tr(),
        hintTextStr: "State",
      ),
      onSaved: (value) {
        setState(() {
          _state = value;
        });
      },
    );
  }

  Widget buildCountryInput(ThemeData theme) {
    return TextFormField(
      // readOnly: true,
      initialValue: widget.userData.country,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your country name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Country".tr(),
        hintTextStr: "Country".tr(),
      ),
      onSaved: (value) {
        setState(() {
          _country = value;
        });
      },
    );
  }

  Widget buildPinCodeInput(ThemeData theme) {
    return TextFormField(
      maxLength: 6,
      initialValue: widget.userData.pincode,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isNotEmpty) {
          if (value.length < 5 || value.length > 6) {
            return 'Please enter a valid pincode';
          }
        }

        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Pin",
        hintTextStr: "Pin",
      ),
      onSaved: (value) {
        setState(() {
          _pinCode = value;
        });
      },
    );
  }

  Widget submitButton() {
    return LargeButton(
      onPressed: () async {
        print('update address');
        if (_addressFormKey.currentState.validate()) {
          _addressFormKey.currentState.save();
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
    var customerUpdate = await UserAccount().updateAddress();
    setState(() {
      _loading = false;
    });
    if (customerUpdate == true) {
      Toast.show('Address was updated successfully!'.tr(), context,
          backgroundColor: Colors.green, duration: Toast.LENGTH_LONG);
      Navigator.pop(context, true);
    } else {
      Toast.show(
          'Something went wrong, please check the forms & try again'.tr(),
          context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          width: double.infinity,
          child: Form(
            key: _addressFormKey,
            child: Column(
              children: [
                buildAddressInput(theme),
                SizedBox(height: 25.0),
                buildStreetInput(theme),
                SizedBox(height: 25.0),
                buildPinCodeInput(theme),
                SizedBox(height: 10.0),
                buildStateInput(theme),
                SizedBox(height: 25.0),
                buildCountryInput(theme),
                SizedBox(height: 30.0),
                submitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
