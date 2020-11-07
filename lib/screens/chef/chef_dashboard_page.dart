import 'package:flutter/material.dart';
import 'package:foodapp_master/components/chef_earning_referral_earning_toggle.dart';
import 'package:foodapp_master/components/referral_earning_card.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import 'chef_local_dashboard_page.dart';

class ChefDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Map userDataMap = context.watch<ChefDataProvider>().chefData;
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
            ChefEarningReferralEarningToggle(
              bgColor: Colors.white,
              pageOne: ChefLocalDashboardPage(),
              pageTwo: ReferralEarningCard(
                userType: 'chef',
                userData: userDataMap,
              ),
            )
          ],
        ),
      ),
    );
  }
}
