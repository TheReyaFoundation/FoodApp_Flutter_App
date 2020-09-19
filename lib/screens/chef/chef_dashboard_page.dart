import 'package:flutter/material.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/screens/chef/chef_global_dashboard_page.dart';

import 'chef_local_dashboard_page.dart';

class ChefDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: Color(0xfff0f4f8),
        child: Column(
          children: [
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
