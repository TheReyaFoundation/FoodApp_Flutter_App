import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:strings/strings.dart';

class InvitedMemberCard extends StatelessWidget {
  InvitedMemberCard({@required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        children: [
          Container(
              width: 50.0,
              height: 50.0,
              child: CircleAvatar(
                backgroundColor: kPrimaryColor,
                child: Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              )),
          SizedBox(width: 10.0),
          Text(
            camelize(name),
            style: kPrimaryLabelStyle,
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
