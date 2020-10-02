import 'package:flutter/material.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/top-app-bar.dart';
import 'package:foodapp_master/screens/chef/chef_global_dashboard_page.dart';
import 'package:foodapp_master/utilities/constants.dart';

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
        ),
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
            LocalGlobalTogglePage(
              bgColor: Colors.white,
              pageOne: ChefLocalDashboardPage(),
              pageTwo: ChefGlobalDashboardPage(),
            )
          ],
        ),
      ),
    );
  }
}
