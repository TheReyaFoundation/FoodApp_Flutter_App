import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/name_avatar.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:strings/strings.dart';

class ReferredUserCard extends StatelessWidget {
  const ReferredUserCard({
    @required this.name,
    @required this.amount,
    this.accentColor,
    @required this.userId,
    this.userType,
    Key key,
  }) : super(key: key);

  final String name;
  final String amount;
  final Color accentColor;
  final String userId;
  final String userType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 50.0,
          height: 50.0,
          child: NameAvatar(
            color: userType == 'customer'
                ? kCustomerPrimaryColor
                : kChefPrimaryColor,
            name: name,
          ),
        ),
        SizedBox(width: 15.0),
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    camelize(name),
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
