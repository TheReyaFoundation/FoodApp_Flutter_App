import 'package:flutter/material.dart';

import '../screens/customer/kitchen_screen.dart';
import 'name_avatar.dart';

class KitchenCard extends StatelessWidget {
  const KitchenCard({
    required this.name,
    required this.location,
    required this.chefId,
    required this.chefPhone,
    Key? key,
  }) : super(key: key);

  final String name;
  final String location;
  final String chefId;
  final String chefPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => KitchenScreen(
                      chefId: chefId,
                      chefPhone: chefPhone,
                    )));
      },
      child: Row(
        children: [
          SizedBox(
            width: 50.0,
            height: 50.0,
            child: NameAvatar(
              color: theme.primaryColor,
              name: name,
            ),
          ),
          const SizedBox(width: 15.0),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${name.substring(0, 1).toUpperCase() + name.substring(1, name.length)}\'s Kitchen',
                        style: theme.textTheme.headline3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 15.0),
                Icon(
                  Icons.arrow_forward,
                  color: theme.primaryColor,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
