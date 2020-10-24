import 'package:flutter/material.dart';
import 'package:foodapp_master/components/chef_earning_referral_earning_toggle.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/referral_earning_card.dart';
import 'package:foodapp_master/screens/chef/chef_referral_dashboard_page.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

import 'chef_local_dashboard_page.dart';

class ChefDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Dashboard',
          style: kWhiteText,
        ).tr(),
        backgroundColor: kPrimaryColor,
      ),
      body: Container(
        color: Color(0xfff0f4f8),
        child: Column(
          children: [
            // TopAppBar(
            //   title: 'Dashboard',
            //   icon: Icons.insert_chart,
            //   color: kPrimaryColor,
            // ),
            ChefEarningReferralEarningToggle(
              bgColor: Colors.white,
              pageOne: ChefLocalDashboardPage(),
              pageTwo: ReferralEarningCard(),
            )
            // LocalGlobalTogglePage(
            //   bgColor: Colors.white,
            //   pageOne: ChefLocalDashboardPage(),
            //   pageTwo: ChefGlobalDashboardPage(),
            // )
          ],
        ),
      ),
    );
  }
}
