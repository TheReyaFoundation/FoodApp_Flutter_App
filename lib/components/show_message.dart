import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ShowMessage extends StatelessWidget {
  const ShowMessage({super.key, required this.message, required this.isError});

  final String message;
  final bool isError;

  Color calculateColor() {
    if (isError == true) {
      return Colors.red;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(color: calculateColor()),
    ).tr();
  }
}
