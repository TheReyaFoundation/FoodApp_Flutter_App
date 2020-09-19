import 'package:flutter/material.dart';

import 'constants.dart';

class InputStyle {
  static InputDecoration textFieldStyle({
    String labelTextStr = "",
    String hintTextStr = "",
    String prefixText = "",
    IconData suffixIcon,
    Function onIconTap,
  }) {
    return InputDecoration(
      labelText: labelTextStr,
      hintText: hintTextStr,
      hintStyle: kInputTextStyle,
      suffixIcon: suffixIcon != null
          ? IconButton(
              onPressed: onIconTap,
              icon: Icon(
                suffixIcon,
                color: kPrimaryColor,
              ),
            )
          : null,
      prefixText: prefixText,
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 2.0),
      ),
    );
  }
}
