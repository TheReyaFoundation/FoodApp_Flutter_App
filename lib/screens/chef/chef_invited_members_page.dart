import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../components/invited_member_card.dart';
import '../../services/user_data.dart';
import '../../utilities/constants.dart';

class ChefInvitedMembersPage extends StatefulWidget {
  const ChefInvitedMembersPage({super.key});

  @override
  State<ChefInvitedMembersPage> createState() => _ChefInvitedMembersPageState();
}

class _ChefInvitedMembersPageState extends State<ChefInvitedMembersPage> {
  final bool _loading = false;
  List<Map> members = [];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Clients').tr(),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: FutureBuilder(
            future: UserData().getJoinedUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.data != null) {
                  if ((snapshot.data as List).isNotEmpty) {
                    var filteredMembers = snapshot.data;
                    // // // print(filteredMembers);
                    return Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: List.generate(
                            (filteredMembers as List).length, (index) {
                          return filteredMembers[index] != null
                              ? Column(
                                  children: [
                                    InvitedMemberCard(
                                      name: filteredMembers[index]['fullName'],
                                    ),
                                    const SizedBox(height: 20.0),
                                  ],
                                )
                              : const SizedBox();
                        }),
                      ),
                    );
                  } else {
                    return const Padding(
                      padding: EdgeInsets.only(top: 50),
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
                          const Icon(
                            Icons.face,
                            color: Colors.black12,
                            size: 100.0,
                          ),
                          Text(
                            'No Members Found',
                            style: theme.textTheme.headline3!
                                .copyWith(color: kLightColor),
                          )
                        ],
                      ),
                    ),
                  );
                }
              } else {
                return const Padding(
                  padding: EdgeInsets.only(top: 40.0),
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
