import 'package:flutter/material.dart';
import 'package:foodapp_master/classes/steps_tab.dart';
import 'package:foodapp_master/components/circle_tab_indicator.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/chef/chef_update_basic_form.dart';
import 'package:foodapp_master/utilities/chef_update_tabs.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/chef_join_tabs.dart';

import 'chef_join_document_form.dart';
import 'chef_update_address_form.dart';
import 'chef_update_bank_form.dart';
import 'chef_update_document_form.dart';

class ChefEditProfileScreen extends StatefulWidget {
  ChefEditProfileScreen({@required this.userData});
  final User userData;
  @override
  _ChefEditProfileScreenState createState() => _ChefEditProfileScreenState();
}

class _ChefEditProfileScreenState extends State<ChefEditProfileScreen>
    with SingleTickerProviderStateMixin {
  TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(vsync: this, length: ChefUpdateTabs().tabs.length);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: ChefJoinTabs().tabs.length,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Edit Profile',
            style: kWhiteText,
          ),
          backgroundColor: kPrimaryColor,
          iconTheme: kWhiteAppBarIconColor,
          bottom: TabBar(
            // onTap: (index) {
            //   setState(() {
            //     _tabController.index = _tabController.previousIndex;
            //   });
            // },
            controller: _tabController,
            isScrollable: true,
            tabs: List<StepTab>.generate(ChefUpdateTabs().tabs.length, (index) {
              return ChefUpdateTabs().tabs[index];
            }),
            indicatorWeight: 5.0,
            indicator: CircleTabIndicator(color: Colors.white, radius: 4),
          ),
        ),
        body: TabBarView(
          // physics: NeverScrollableScrollPhysics(),
          controller: _tabController,
          children: [
            ChefUpdateBankForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
            ChefUpdateDocumentForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
            //Basic Details Form
            ChefUpdateBasicForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
            ChefUpdateAddressForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
          ],
        ),
      ),
    );
  }
}
