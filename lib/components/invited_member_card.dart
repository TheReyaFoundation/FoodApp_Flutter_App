import 'package:flutter/material.dart';
import 'package:foodapp_master/components/name_avatar.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:strings/strings.dart';

class InvitedMemberCard extends StatelessWidget {
  InvitedMemberCard({@required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      child: Row(
        children: [
          Container(
              width: 50.0,
              height: 50.0,
              child: NameAvatar(
                name: name,
                color: kChefPrimaryColor,
              )),
          SizedBox(width: 10.0),
          Text(
            camelize(name),
            style: theme.textTheme.headline3,
          ),
          Spacer(),
          InkWell(
            onTap: () {},
            child: Container(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Joined',
                style: TextStyle(color: Colors.green),
              ),
            ),
          )
        ],
      ),
    );
  }
}
