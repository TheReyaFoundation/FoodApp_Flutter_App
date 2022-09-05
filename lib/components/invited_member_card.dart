import 'package:flutter/material.dart';
import 'package:stringr/stringr.dart';

import '../utilities/constants.dart';
import 'name_avatar.dart';

class InvitedMemberCard extends StatelessWidget {
  const InvitedMemberCard({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
            width: 50.0,
            height: 50.0,
            child: NameAvatar(
              name: name,
              color: kChefPrimaryColor,
            )),
        const SizedBox(width: 10.0),
        Text(
          name.camelCase(),
          style: theme.textTheme.headline3,
        ),
        const Spacer(),
        InkWell(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(5.0),
            child: const Text(
              'Joined',
              style: TextStyle(color: Colors.green),
            ),
          ),
        )
      ],
    );
  }
}
