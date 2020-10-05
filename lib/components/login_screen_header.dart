import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class LoginScreenHeader extends StatelessWidget {
  LoginScreenHeader({@required this.joinAs});

  final String joinAs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: kBoxShadow,
          ),
          child: Column(
            children: [
              SizedBox(height: 20.0),
              Image.asset(
                'assets/images/logoLogin@3x.png',
                width: constraints.maxWidth > 700
                    ? 100.0
                    : MediaQuery.of(context).size.width * 0.2,
              ),
              SizedBox(height: 20.0),
              Text(
                'Login As $joinAs',
                style: kHeadTextStyle,
              ),
              SizedBox(height: 10.0),
              Text(
                'Please enter your phone number and we will\nsend you an “OTP” to continue',
                style: kSecondaryTextStyle,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20.0)
            ],
          ),
        );
      },
    );
  }
}
