import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp/screens/customer/account_deletion_screens/account_deletion_screen.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../components/large_button.dart';
import '../../models/user_model.dart';
import '../../services/user_account.dart';
import '../../utilities/input_decoration_style.dart';


class CustomerUpdateBasicForm extends StatefulWidget {
  const CustomerUpdateBasicForm({
    required this.userData,
  });

  final User userData;

  @override
  _CustomerUpdateBasicFormState createState() =>
      _CustomerUpdateBasicFormState();
}

class _CustomerUpdateBasicFormState extends State<CustomerUpdateBasicForm> {
  final _basicFormKey = GlobalKey<FormState>();
  bool _loading = false;
  late bool isCompleted;
  String _name = '';
  String _phone = '';
  String _email = '';

  Widget buildNameInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.fullName,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if(value!=null){
          if (value.isEmpty) {
          return 'Please enter your name';
        }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Full Name", hintTextStr: "Full Name"),
      onSaved: (value) {
        if(value!=null){
          setState(() {
          _name = value;
        });
        }
      },
    );
  }

  Widget buildPhoneInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.phoneNumber,
      readOnly: true,
      style: theme.textTheme.bodyText1,
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Mobile Number", hintTextStr: "Mobile Number"),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        if(value!=null){
          setState(() {
          _phone = value;
        });
        }
      },
    );
  }

  Widget buildEmailInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.email,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if(value!=null){
          if (!RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
            .hasMatch(value)) {
          return 'Please enter a valid email';
        }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Email", hintTextStr: "Email"),
      onSaved: (value) {
        if(value!=null){
          setState(() {
          _email = value;
        });
        }
      },
    );
  }

  Widget buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_basicFormKey.currentState!.validate()) {
          _basicFormKey.currentState?.save();
          Map userUpdateBasic = {
            'name': _name,
            'phone': _phone,
            'email': _email,
          };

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
    var customerUpdate = await UserAccount().updateBasic(basicData);
    setState(() {
      _loading = false;
    });
    if (customerUpdate == true) {
      Fluttertoast.showToast(msg: 'Details was updated successfully!'.tr(),
          backgroundColor: Colors.green, toastLength: Toast.LENGTH_LONG);
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(msg:
          'Something went wrong, please check the forms & try again'.tr(),);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            width: double.infinity,
            child: Form(
              key: _basicFormKey,
              child: Column(
                children: [
                  // full name
                  buildNameInput(theme),
                  const SizedBox(height: 25.0),
                  buildPhoneInput(theme),
                  const SizedBox(height: 25.0),
                  buildEmailInput(theme),
                  const SizedBox(height: 30.0),
                  buildSubmitButton(),
                  const SizedBox(height: 20.0),
                  TextButton(child: const Text('Request for account deletion', style: TextStyle(color: Colors.red, fontSize: 15.0),),
                  onPressed: (){
                    Navigator.push((context),
                                CupertinoPageRoute(builder: (context) {
                                return AccountDeletionScreen(userData: widget.userData,);
                              }));
                  },)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}