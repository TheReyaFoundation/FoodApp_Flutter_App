import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class CustomerOrdersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Orders',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: Container(),
    );
  }
}
