import 'package:flutter/material.dart';
import 'package:cricview/screens/chef/dashboard_screen/components/chef_earning_referral_earning_toggle.dart';
import 'package:cricview/components/referral_earning_card.dart';
import 'package:cricview/providers/chef_data_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'chef_local_dashboard_page.dart';

class ChefDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Map userDataMap = context.watch<ChefDataProvider>().chefData;
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard').tr(),
      ),
      body: Container(
        color: Color(0xfff0f4f8),
        // child: Column(
        //   children: [
        //     ChefEarningReferralEarningToggle(
        //       bgColor: Colors.white,
        //       pageOne: ChefLocalDashboardPage(),
        //       pageTwo: ReferralEarningCard(
        //         userType: 'chef',
        //         userData: userDataMap,
        //       ),
        //     )
        //   ],
        // ),
      ),
    );
  }
}
