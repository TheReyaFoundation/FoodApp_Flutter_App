import 'package:flutter/material.dart';

import '../../../classes/steps_tab.dart';
import '../../../components/circle_tab_indicator.dart';
import '../../../models/user_model.dart';
import 'chef_update_address_form.dart';
import 'chef_update_bank_form.dart';
import 'chef_update_basic_form.dart';
import 'chef_update_document_form.dart';
import 'chef_update_tabs.dart';

class ChefEditProfileScreen extends StatefulWidget {
  const ChefEditProfileScreen({super.key, required this.userData});
  final User userData;
  @override
  State<ChefEditProfileScreen> createState() => _ChefEditProfileScreenState();
}

class _ChefEditProfileScreenState extends State<ChefEditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // // // print(widget.userData.address);
    // // // print(widget.userData.street);
    // // // print(widget.userData.pincode);
    // // // print(widget.userData.state);
    // // // print(widget.userData.country);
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
    // final theme = Theme.of(context);
    return DefaultTabController(
      length: ChefUpdateTabs().tabs.length,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: const Text('Edit Profile'),
          bottom: TabBar(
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
