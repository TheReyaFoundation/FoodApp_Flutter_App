import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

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
              ).tr(),
              SizedBox(height: 10.0),
              Text(
                'Please enter your phone number and we will \n send you an “OTP” to continue',
                style: kSecondaryTextStyle,
                textAlign: TextAlign.center,
              ).tr(),
              SizedBox(height: 20.0)
            ],
          ),
        );
      },
    );
  }
}
