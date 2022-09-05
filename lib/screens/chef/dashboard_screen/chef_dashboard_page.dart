import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/referral_earning_card.dart';
import '../../../providers/chef_data_provider.dart';
import 'chef_local_dashboard_page.dart';
import 'components/chef_earning_referral_earning_toggle.dart';

class ChefDashboardPage extends StatelessWidget {
  const ChefDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> userDataMap = context.watch<ChefDataProvider>().chefData;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard').tr(),
      ),
      body: Container(
        color: const Color(0xfff0f4f8),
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
