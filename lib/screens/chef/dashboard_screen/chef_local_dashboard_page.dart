import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/dashboard_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/chef_data_provider.dart';
import '../../../services/dashboard.dart';
import '../../../services/user_data.dart';
import '../update_screens/chef_edit_profile_screen.dart';
import 'components/all_order_earning_card.dart';
import 'components/daily_order_earning_card.dart';
import 'components/monthly_earning_card.dart';

class ChefLocalDashboardPage extends StatelessWidget {
  DateFormat formatDate = DateFormat('yyyy-MM-dd');
  //this hardcoded start date as discussed
  String appStartDate = '2020-10-10';
  DateTime today = DateTime.now();

  ChefLocalDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Map<String, dynamic> userDataMap =
        context.watch<ChefDataProvider>().chefData;
    late User userData;
    userData = User.fromJson(userDataMap);
    // // // print("userdata===============${userData.fullName}");
    // // // print("userdata===============${userData.address}");
    // // // print("userdata===============${userData.street}");
    // // // print("userdata===============${userData.pincode}");
    // // // print("userdata===============${userData.state}");
    // // // print("userdata===============${userData.country}");
    return SingleChildScrollView(
      child: FutureBuilder(
        future: Dashboard().getTodayDashboardData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.data != null) {
            DashboardModel data = snapshot.data as DashboardModel;

            return Container(
              child: Column(
                children: [
                  const SizedBox(height: 5.0),
                  //today's details
                  FutureBuilder(
                    future: Dashboard()
                        .getAllEarning(appStartDate, formatDate.format(today)),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        DashboardModel allData =
                            snapshot.data as DashboardModel;
                        return AllOrderEarningCard(
                          orders: allData.totalProviderOrdersCount.toString(),
                          earning: allData.totalEarningOfProvider.toString(),
                        );
                      } else {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 5.0),
                  if (userData != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          String? getCurrentUserPhone =
                              await UserData().getCurrentUserPhone();
                          if (getCurrentUserPhone != null) {
                            var userDetails = await UserData()
                                .getChefData(phoneNumber: getCurrentUserPhone);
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
                          'Enable Bank Transfer'.tr(),
                          style: theme.textTheme.headline3!
                              .copyWith(color: theme.primaryColor),
                        ),
                      ),
                    ),
                  const SizedBox(height: 5.0),
                  //today's details
                  DailyOrderEarningCard(
                    orders: data.totalProviderOrdersCount.toString(),
                    earning: data.totalEarningOfProvider.toString(),
                  ),
                  const SizedBox(height: 10.0),
                  //monthly earning
                  const Padding(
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
                  const SizedBox(height: 30.0),
                  // LargeIconButton(
                  //     text: 'EXPORT', icon: Icons.forward, onPressed: () {}),
                  const SizedBox(height: 50.0)
                ],
              ),
            );
          } else {
            return Center(
              child: Column(
                children: const [
                  SizedBox(height: 50.0),
                  Center(child: CircularProgressIndicator()),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
