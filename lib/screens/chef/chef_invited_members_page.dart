import 'package:flutter/material.dart';
import 'package:foodapp_master/components/invited_member_card.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefInvitedMembersPage extends StatefulWidget {
  @override
  _ChefInvitedMembersPageState createState() => _ChefInvitedMembersPageState();
}

class _ChefInvitedMembersPageState extends State<ChefInvitedMembersPage> {
  bool _loading = false;
  List<Map> members = [];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('My Clients').tr(),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: FutureBuilder(
            future: UserData().getJoinedUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.data != null) {
                  if (snapshot.data.length > 0) {
                    var filteredMembers = snapshot.data;
                    print(filteredMembers);
                    return Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children:
                            List.generate(filteredMembers.length, (index) {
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
                    return Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: Center(
                        child: Text('Opps.. No members found'),
                      ),
                    );
                  }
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
                            style: theme.textTheme.headline3
                                .copyWith(color: kLightColor),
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
