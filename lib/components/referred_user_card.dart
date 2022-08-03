import 'package:flutter/material.dart';
import 'package:stringr/stringr.dart';

import '../utilities/constants.dart';
import 'name_avatar.dart';

class ReferredUserCard extends StatelessWidget {
  const ReferredUserCard({
    required this.name,
    required this.amount,
    this.accentColor,
    required this.userId,
    this.userType,
    Key? key,
  }) : super(key: key);

  final String name;
  final String amount;
  final Color? accentColor;
  final String userId;
  final String? userType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 50.0,
          height: 50.0,
          child: NameAvatar(
            color: userType == 'customer'
                ? kCustomerPrimaryColor
                : kChefPrimaryColor,
            name: name,
          ),
        ),
        const SizedBox(width: 15.0),
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.camelCase(),
                    style: theme.textTheme.headline2,
                  ),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }
}
