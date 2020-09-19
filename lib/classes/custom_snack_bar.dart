import 'package:flutter/material.dart';

class CustomSnackBar {
  void showSnackBar(
      {@required String text, bool isError, BuildContext context}) {
    Scaffold.of(context).showSnackBar(SnackBar(
      backgroundColor: isError == true ? Colors.red : Colors.green,
      content:
          Container(margin: EdgeInsets.only(bottom: 20.0), child: Text(text)),
    ));
  }
}
