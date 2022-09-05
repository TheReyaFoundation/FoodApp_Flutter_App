import 'package:flutter/material.dart';

class CustomSnackBar {
  static void showSnackBar(
      {required String text,
      required bool isError,
      required BuildContext context}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isError == true ? Colors.red : Colors.green,
      content: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyText1!
            .copyWith(color: Colors.white),
      ),
    ));
  }
}
