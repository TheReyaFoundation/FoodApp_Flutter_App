import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/models/user_model.dart';

import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';

class ChefUpdateBasicForm extends StatefulWidget {
  ChefUpdateBasicForm({
    @required this.tabController,
    @required this.userData,
  });

  final TabController tabController;
  final User userData;

  @override
  _ChefUpdateBasicFormState createState() => _ChefUpdateBasicFormState();
}

class _ChefUpdateBasicFormState extends State<ChefUpdateBasicForm> {
  final _basicFormKey = GlobalKey<FormState>();
  bool _loading = false;
  bool isCompleted;
  String _name;
  String _phone;
  String _email;

  Widget buildNameInput() {
    return TextFormField(
      initialValue: widget.userData.fullName,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter your name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name", hintTextStr: "Full Name"),
      onSaved: (value) {
        setState(() {
          _name = value;
        });
      },
    );
  }

  Widget buildPhoneInput() {
    return TextFormField(
      initialValue: widget.userData.phoneNumber,
      readOnly: true,
      style: kInputTextStyle,
      decoration: InputDecoration(
        hintText: 'Mobile Number',
        hintStyle: kInputTextStyle,
      ),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        setState(() {
          _phone = value;
        });
      },
    );
  }

  Widget buildEmailInput() {
    return TextFormField(
      initialValue: widget.userData.email,
      style: kInputTextStyle,
      validator: (value) {
        if (!RegExp(
                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
            .hasMatch(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email", hintTextStr: "Email"),
      onSaved: (value) {
        setState(() {
          _email = value;
        });
      },
    );
  }

  Widget buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState.validate()) {
          _basicFormKey.currentState.save();
          SharedPreferences prefs = await SharedPreferences.getInstance();
          Map userUpdateBasic = {
            'name': _name,
            'phone': _phone,
            'email': _email,
          };
          // prefs.setString('userUpdateBasic', jsonEncode(userUpdateBasic));
          // setState(() {
          //   isCompleted = true;
          // });

          _updateBasic(userUpdateBasic);
        }
      },
      text: 'SUBMIT'.tr(),
    );
  }

  void _updateBasic(Map basicData) async {
    setState(() {
      _loading = true;
    });
    var chefUpdate = await UserAccount().updateBasic(basicData);
    setState(() {
      _loading = false;
    });
    if (chefUpdate == true) {
      Navigator.pop(context, true);
    } else {
      Toast.show(
          'Something went wrong, please check the forms & try again'.tr(),
          context);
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
            key: _basicFormKey,
            child: Column(
              children: [
                // full name
                buildNameInput(),
                SizedBox(height: 25.0),
                buildPhoneInput(),
                SizedBox(height: 25.0),
                buildEmailInput(),
                SizedBox(height: 30.0),
                buildSubmitButton(),

                SizedBox(height: 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
