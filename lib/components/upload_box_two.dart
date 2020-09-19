import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class UploadBoxTwo extends StatelessWidget {
  UploadBoxTwo({@required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: kUploadBackgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(
        Icons.add,
        color: kPrimaryColor,
        size: 25.0,
      ),
    );
  }
}
