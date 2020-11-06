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
  // List<Map> filteredMembers = [];

  @override
  void initState() {
    super.initState();

    // _getJoinedMembers();
  }

  // void _getJoinedMembers() async {
  //   setState(() {
  //     _loading = true;
  //     members = [];
  //     filteredMembers = [];
  //   });
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //   String getCurrentUserPhone = prefs.getString('customerPhone');
  //   var userDetails =
  //       await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);
  //
  //   if (userDetails != null) {
  //     List joinedProviderIds = userDetails['User']['joinedConsumerIds'];
  //     if (joinedProviderIds != []) {
  //       for (var providerId in joinedProviderIds) {
  //         Map userData = await UserData().getChefWithId(providerId);
  //         if (userData != null) {
  //           setState(() {
  //             members.add(userData['User']);
  //             filteredMembers.add(userData['User']);
  //           });
  //         }
  //       }
  //     }
  //     setState(() => _loading = false);
  //   } else {
  //     setState(() => _loading = false);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Clients'),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: FutureBuilder(
            future: UserData().getJoinedUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.data != null) {
                  var filteredMembers = snapshot.data;
                  print(filteredMembers);
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: List.generate(filteredMembers.length, (index) {
                        return filteredMembers[index] != null
                            ? Column(
                                children: [
                                  InvitedMemberCard(
                                    name: filteredMembers[index]['fullName'],
                                  ),
                                  SizedBox(height: 20.0),
                                ],
                              )
                            : SizedBox();
                      }),
                    ),
                  );
                } else {
                  return Center(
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
                  );
                }
              } else {
                return Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
