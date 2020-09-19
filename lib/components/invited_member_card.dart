import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class InvitedMemberCard extends StatelessWidget {
  InvitedMemberCard({@required this.name, @required this.phone});

  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        children: [
          Container(
            width: 50.0,
            height: 50.0,
            child: CircleAvatar(
              backgroundImage: AssetImage('assets/images/avatar.jpg'),
            ),
          ),
          SizedBox(width: 10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Arun Kumar',
                style: kPrimaryLabelStyle,
              ),
              SizedBox(height: 4.0),
              Text(
                '+91 9827654498',
                style: kSecondaryLabelStyle,
              ),
            ],
          ),
          Spacer(),
          InkWell(
            onTap: () {},
            child: Container(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Accept',
                style: TextStyle(color: Colors.green),
              ),
            ),
          )
        ],
      ),
    );
  }
}
