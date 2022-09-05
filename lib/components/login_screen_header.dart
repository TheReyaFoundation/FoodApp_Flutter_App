import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class LoginScreenHeader extends StatelessWidget {
  const LoginScreenHeader({super.key, required this.joinAs});

  final String joinAs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: kBoxShadow,
          ),
          child: Column(
            children: [
              const SizedBox(height: 20.0),
              Image.asset(
                'assets/images/logoLogin@3x.png',
                width: MediaQuery.of(context).size.width * 0.2,
              ),
              const SizedBox(height: 20.0),
              Text(
                'Login As $joinAs',
                style: theme.textTheme.headline2,
              ).tr(),
              const SizedBox(height: 10.0),
              Text(
                'Please enter your phone number and we will \n send you an “OTP” to continue',
                style: theme.textTheme.subtitle2,
                textAlign: TextAlign.center,
              ).tr(),
              const SizedBox(height: 20.0)
            ],
          ),
        );
      },
    );
  }
}
