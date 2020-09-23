import 'package:flutter/material.dart';
import 'package:foodapp_master/components/invited_member_card.dart';
import 'package:foodapp_master/utilities/constants.dart';

class ChefInvitedMembersPage extends StatefulWidget {
  @override
  _ChefInvitedMembersPageState createState() => _ChefInvitedMembersPageState();
}

class _ChefInvitedMembersPageState extends State<ChefInvitedMembersPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Members'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 50.0),
              child: Column(
                children: [
                  Icon(
                    Icons.face,
                    color: Colors.black12,
                    size: 100.0,
                  ),
                  Text(
                    'No Members Found',
                    style: kSecondaryLabelStyle,
                  )
                ],
              ),
            ),
          ),
          // child: Column(
          //   children: [
          //     InvitedMemberCard(
          //       name: 'Arun Kumar',
          //       phone: '+91 9827654498',
          //     ),
          //     SizedBox(height: 20.0),
          //     InvitedMemberCard(
          //       name: 'Arun Kumar',
          //       phone: '+91 9827654498',
          //     ),
          //     SizedBox(height: 20.0),
          //     InvitedMemberCard(
          //       name: 'Arun Kumar',
          //       phone: '+91 9827654498',
          //     ),
          //     SizedBox(height: 20.0),
          //     InvitedMemberCard(
          //       name: 'Arun Kumar',
          //       phone: '+91 9827654498',
          //     ),
          //     SizedBox(height: 20.0),
          //     InvitedMemberCard(
          //       name: 'Arun Kumar',
          //       phone: '+91 9827654498',
          //     ),
          //   ],
          // ),
        ),
      ),
    );
  }
}
