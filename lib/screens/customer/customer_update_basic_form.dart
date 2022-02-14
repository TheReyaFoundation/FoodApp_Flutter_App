import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:toast/toast.dart';


class CustomerUpdateBasicForm extends StatefulWidget {
  CustomerUpdateBasicForm({
    @required this.userData,
  });

  final User userData;

  @override
  _CustomerUpdateBasicFormState createState() =>
      _CustomerUpdateBasicFormState();
}

class _CustomerUpdateBasicFormState extends State<CustomerUpdateBasicForm> {
  final _basicFormKey = GlobalKey<FormState>();
  bool _loading = false;
  bool isCompleted;
  String _name;
  String _phone;
  String _email;

  Widget buildNameInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.fullName,
      style: theme.textTheme.bodyText1,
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

  Widget buildPhoneInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.phoneNumber,
      readOnly: true,
      style: theme.textTheme.bodyText1,
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Mobile Number", hintTextStr: "Mobile Number"),
      keyboardType: TextInputType.phone,
      onSaved: (value) {
        setState(() {
          _phone = value;
        });
      },
    );
  }

  Widget buildEmailInput(ThemeData theme) {
    return TextFormField(
      initialValue: widget.userData.email,
      style: theme.textTheme.bodyText1,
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
      Toast.show('Details was updated successfully!'.tr(), context,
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Profile"),
        centerTitle: true,
      ),
      body: ModalProgressHUD(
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
                  buildNameInput(theme),
                  SizedBox(height: 25.0),
                  buildPhoneInput(theme),
                  SizedBox(height: 25.0),
                  buildEmailInput(theme),
                  SizedBox(height: 30.0),
                  buildSubmitButton(),
                  SizedBox(height: 20.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}