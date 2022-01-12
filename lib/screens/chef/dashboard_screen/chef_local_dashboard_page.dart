import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/chef/dashboard_screen/components/all_order_earning_card.dart';
import 'package:foodapp_master/screens/chef/dashboard_screen/components/daily_order_earning_card.dart';
import 'package:foodapp_master/screens/chef/dashboard_screen/components/monthly_earning_card.dart';
import 'package:foodapp_master/models/dashboard_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/screens/chef/update_screens/chef_edit_profile_screen.dart';
import 'package:foodapp_master/services/dashboard.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefLocalDashboardPage extends StatelessWidget {
  DateFormat formatDate = DateFormat('yyyy-MM-dd');
  //this hardcoded start date as discussed
  String appStartDate = '2020-10-10';
  DateTime today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Map userDataMap = context.watch<ChefDataProvider>().chefData;
    User userData;
    if (userDataMap != null) {
      userData = User.fromJson(userDataMap);
    }
    // print("userdata===============${userData.fullName}");
    // print("userdata===============${userData.address}");
    // print("userdata===============${userData.street}");
    // print("userdata===============${userData.pincode}");
    // print("userdata===============${userData.state}");
    // print("userdata===============${userData.country}");
    return SingleChildScrollView(
      child: FutureBuilder(
        future: Dashboard().getTodayDashboardData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.data != null) {
            DashboardModel data = snapshot.data;

            return Container(
              child: Column(
                children: [
                  SizedBox(height: 5.0),
                  //today's details
                  FutureBuilder(
                    future: Dashboard()
                        .getAllEarning(appStartDate, formatDate.format(today)),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        DashboardModel allData = snapshot.data;
                        return AllOrderEarningCard(
                          orders: allData.totalProviderOrdersCount.toString(),
                          earning: allData.totalEarningOfProvider.toString(),
                        );
                      } else {
                        return Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                    },
                  ),
                  SizedBox(height: 5.0),
                  if (userData != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          String getCurrentUserPhone = await UserData().getCurrentUserPhone();
                          var userDetails =
                              await UserData().getChefData(phoneNumber: getCurrentUserPhone);
                          if (userDetails != null) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ChefEditProfileScreen(
                                        userData: userDetails.user)));
                          }
                        },
                        child: Text(
                          'Enable Bank Transfer'.tr(),
                          style: theme.textTheme.headline3
                              .copyWith(color: theme.primaryColor),
                        ),
                      ),
                    ),
                  SizedBox(height: 5.0),
                  //today's details
                  DailyOrderEarningCard(
                    orders: data.totalProviderOrdersCount.toString(),
                    earning: data.totalEarningOfProvider.toString(),
                  ),
                  SizedBox(height: 10.0),
                  //monthly earning
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 15.0,
                    ),
                    child: MonthlyEarningCard(
                      totalOrders: '0020',
                      totalEarning: '',
                    ),
                  ),
                  //button
                  SizedBox(height: 30.0),
                  // LargeIconButton(
                  //     text: 'EXPORT', icon: Icons.forward, onPressed: () {}),
                  SizedBox(height: 50.0)
                ],
              ),
            );
          } else {
            return Center(
              child: Column(
                children: [
                  SizedBox(height: 50.0),
                  CircularProgressIndicator(),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
