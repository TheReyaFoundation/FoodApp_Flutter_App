import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomTextField extends StatelessWidget {

  final TextEditingController controller;
  final String hintLabelText;
  final Function onSaved;

  CustomTextField({ this.controller, this.onSaved, this.hintLabelText});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: Theme.of(context).textTheme.bodyText1,
      maxLength: 50,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the equipment Name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: '$hintLabelText'.tr(),
        labelTextStr: '$hintLabelText'.tr(),
      ),
      onSaved: (value) {
        onSaved(value);
      },
    );
  }
}

