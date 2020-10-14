import 'package:flutter/material.dart';
import 'package:foodapp_master/components/invited_member_card.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChefInvitedMembersPage extends StatefulWidget {
  @override
  _ChefInvitedMembersPageState createState() => _ChefInvitedMembersPageState();
}

class _ChefInvitedMembersPageState extends State<ChefInvitedMembersPage> {
  bool _loading = false;
  List<Map> members = [];
  List<Map> filteredMembers = [];

  @override
  void initState() {
    super.initState();

    _getJoinedMembers();
  }

  void _getJoinedMembers() async {
    setState(() {
      _loading = true;
      members = [];
      filteredMembers = [];
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String getCurrentUserPhone = prefs.getString('customerPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

    if (userDetails != null) {
      List joinedProviderIds = userDetails['User']['joinedConsumerIds'];
      if (joinedProviderIds != []) {
        for (var providerId in joinedProviderIds) {
          Map userData = await UserData().getChefWithId(providerId);
          if (userData != null) {
            setState(() {
              members.add(userData['User']);
              filteredMembers.add(userData['User']);
            });
          }
        }
      }
      setState(() => _loading = false);
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Members'),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: filteredMembers.length > 0
                ? Column(
                    children: List.generate(filteredMembers.length, (index) {
                      return Column(
                        children: [
                          InvitedMemberCard(
                            name: filteredMembers[index]['fullName'],
                            phone: filteredMembers[index]['phoneNumber'],
                          ),
                          SizedBox(height: 20.0),
                        ],
                      );
                    }),
                  )
                : Center(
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
      ),
    );
  }
}
