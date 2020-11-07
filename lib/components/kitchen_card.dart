import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/kitchen_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';

class KitchenCard extends StatelessWidget {
  const KitchenCard({
    @required this.name,
    @required this.location,
    @required this.chefId,
    @required this.chefPhone,
    Key key,
  }) : super(key: key);

  final String name;
  final String location;
  final String chefId;
  final String chefPhone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 70.0,
          height: 70.0,
          child: CircleAvatar(
            backgroundImage: AssetImage('assets/images/chef_avatar.jpg'),
          ),
        ),
        SizedBox(width: 15.0),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${name.substring(0, 1).toUpperCase() + name.substring(1, name.length)}\'s Kitchen',
                      style: kDishTitleTextStyle,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 15.0),
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => KitchenScreen(
                                    chefId: chefId,
                                    chefPhone: chefPhone,
                                  )));
                    },
                    icon: Icon(
                      Icons.arrow_forward,
                      color: kCustomerPrimaryColor,
                    ),
                  )
                ],
              )
            ],
          ),
        )
      ],
    );
  }
}
