import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../screens/chef/update_screens/chef_edit_profile_screen.dart';
import '../screens/customer/update_bank_details_screen.dart';
import '../services/referral.dart';
import '../services/user_data.dart';
import 'referred_user_card.dart';

class ReferralEarningCard extends StatefulWidget {
  const ReferralEarningCard(
      {super.key, required this.userType, required this.userData});
  final String userType;
  final Map<String, dynamic> userData;
  @override
  State<ReferralEarningCard> createState() => _ReferralEarningCardState();
}

class _ReferralEarningCardState extends State<ReferralEarningCard> {
  DateFormat formatDate = DateFormat('yyyy-MM-dd');
  //start date of the app
  final String _appStartDate = '2020-10-10';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _lastDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Map<String, dynamic> userData = widget.userData;
    late User chefData;
    if (widget.userType == 'chef') {
      chefData = User.fromJson(userData);
    }
    return FutureBuilder(
      future: Referral().fetchReferredUsers(
          startDate: formatDate.format(_startDate),
          lastDate: formatDate.format(_lastDate),
          userType: widget.userType),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          var data = snapshot.data;
          if ((snapshot.data as Map)['message'] == "No referral Earning") {
            data = {
              "earnings": {
                "totalReferralEarning": 0,
                "totalReferralPaid": 0,
                "allReferrals": []
              }
            };
          }
          if (data != null) {
            return SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder(
                      future: Referral().fetchReferredUsers(
                          startDate: _appStartDate,
                          lastDate: formatDate.format(_lastDate),
                          userType: widget.userType),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          var allReferralEarningData = snapshot.data;
                          if ((snapshot.data as Map)['message'] ==
                              "No referral Earning") {
                            allReferralEarningData = {
                              "earnings": {
                                "totalReferralEarning": 0,
                                "totalReferralPaid": 0,
                                "allReferrals": []
                              }
                            };
                          }
                          if (allReferralEarningData != null) {
                            return SizedBox(
                              width: double.infinity,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Card(
                                      elevation: 5.0,
                                      child: Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'TOTAL REFERRAL \nEARNINGS',
                                              style: theme.textTheme.bodyText1!
                                                  .copyWith(
                                                      color:
                                                          theme.primaryColor),
                                            ).tr(),
                                            const SizedBox(height: 10.0),
                                            Text(
                                              '${userData != null ? userData['currency'] : '...'} ${(allReferralEarningData as Map)['earnings']['totalReferralEarning']}',
                                              style: theme.textTheme.bodyText2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Card(
                                      elevation: 5.0,
                                      child: Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'TOTAL REFERRAL \nPAID',
                                              style: theme.textTheme.bodyText1!
                                                  .copyWith(
                                                      color:
                                                          theme.primaryColor),
                                            ).tr(),
                                            const SizedBox(height: 10.0),
                                            Text(
                                              '${userData != null ? userData['currency'] : '...'} ${allReferralEarningData['earnings']['totalReferralPaid']}',
                                              style: theme.textTheme.bodyText2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                        } else {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                      },
                    ),
                    const SizedBox(height: 10.0),
                    //if user is not chef redirect to UpdateBankDetailsScreen
                    if (widget.userType != 'chef')
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () async {
                            String? getCurrentUserPhone =
                                await UserData().getCurrentUserPhone();
                            if (getCurrentUserPhone != null) {
                              var userDetails = await UserData()
                                  .getCustomerData(
                                      phoneNumber: getCurrentUserPhone);
                              if (userDetails != null) {
                                Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                        builder: (context) =>
                                            UpdateBankDetailsScreen(
                                              userData: userDetails['User'],
                                            )));
                              }
                            }
                          },
                          child: Text(
                            'Enable Bank Transfer',
                            style: theme.textTheme.headline3!
                                .copyWith(color: theme.primaryColor),
                          ).tr(),
                        ),
                      ),
                    //if user is chef redirect to chefEditProfile
                    if (widget.userType == 'chef')
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () async {
                            String? getCurrentUserPhone =
                                await UserData().getCurrentUserPhone();
                            if (getCurrentUserPhone != null) {
                              var userDetails = await UserData().getChefData(
                                  phoneNumber: getCurrentUserPhone);
                              if (userDetails != null) {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            ChefEditProfileScreen(
                                                userData: userDetails.user)));
                              }
                            }
                          },
                          child: Text(
                            'Enable Bank Transfer',
                            style: theme.textTheme.headline3!
                                .copyWith(color: theme.primaryColor),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Time Duration',
                          style: theme.textTheme.bodyText1,
                        ).tr(),
                        const Divider(),
                        Row(
                          children: [
                            const Text('From'),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                showDatePicker(
                                  context: context,
                                  initialDate: _startDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                ).then((value) {
                                  // // // print(value);
                                  if (value != null) {
                                    setState(() {
                                      _startDate = value;
                                    });
                                  }
                                });
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.date_range,
                                    color: theme.primaryColor,
                                  ),
                                  const SizedBox(width: 5.0),
                                  Text(
                                    formatDate.format(_startDate),
                                    style: theme.textTheme.bodyText1!.copyWith(
                                        color: theme.primaryColor,
                                        fontWeight: FontWeight.w400),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          children: [
                            const Text('To'),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                showDatePicker(
                                  context: context,
                                  initialDate: _lastDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                ).then((value) {
                                  if (value != null) {
                                    setState(() {
                                      _lastDate = value;
                                    });
                                  }
                                });
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.date_range,
                                    color: theme.primaryColor,
                                  ),
                                  const SizedBox(width: 5.0),
                                  Text(
                                    formatDate.format(_lastDate),
                                    style: theme.textTheme.bodyText1!.copyWith(
                                        color: theme.primaryColor,
                                        fontWeight: FontWeight.w400),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 20.0),
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            elevation: 5.0,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'EARNINGS',
                                    style: theme.textTheme.headline2!
                                        .copyWith(color: theme.primaryColor),
                                  ).tr(),
                                  const SizedBox(height: 10.0),
                                  Text(
                                    '${userData != null ? userData['currency'] : '...'} ${(data as Map)['earnings']['totalReferralEarning']}',
                                    style: theme.textTheme.bodyText2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Card(
                            elevation: 5.0,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PAID',
                                    style: theme.textTheme.headline2!
                                        .copyWith(color: theme.primaryColor),
                                  ).tr(),
                                  const SizedBox(height: 10.0),
                                  Text(
                                    '${userData != null ? userData['currency'] : '...'} ${data['earnings']['totalReferralPaid']}',
                                    style: theme.textTheme.bodyText2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 30.0),
                    Text(
                      'All Referrals',
                      style: theme.textTheme.headline2,
                    ).tr(),
                    const SizedBox(height: 20.0),

                    if ((data['earnings']['allReferrals']?.length ?? 0) > 0)
                      Column(
                        children: List.generate(
                          data['earnings']['allReferrals'].length,
                          (index) => Column(
                            children: [
                              ReferredUserCard(
                                userId:
                                    '${(data as Map)['earnings']['allReferrals'][index]['userId']}',
                                name:
                                    '${(data)['earnings']['allReferrals'][index]['fullName']}',
                                amount: '',
                                userType: widget.userType,
                              ),
                              const Divider(),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
