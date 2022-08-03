import 'package:flutter/material.dart';

import 'constants.dart';

class InputStyle {
  static InputDecoration textFieldStyle({
    String labelTextStr = "",
    String hintTextStr = "",
    String prefixText = "",
    IconData? suffixIcon,
    Function? onIconTap,
  }) {
    return InputDecoration(
      labelText: labelTextStr,
      hintText: hintTextStr,
      hintStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
        color: Color.fromRGBO(147, 159, 174, 1),
      ),
      suffixIcon: suffixIcon != null
          ? IconButton(
              onPressed: () => onIconTap,
              icon: Icon(
                suffixIcon,
                color: kChefPrimaryColor,
              ),
            )
          : null,
      prefixText: prefixText,
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 2.0),
      ),
    );
  }
}
