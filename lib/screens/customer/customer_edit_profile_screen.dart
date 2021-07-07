import 'package:flutter/material.dart';
import 'package:cricview/classes/steps_tab.dart';
import 'package:cricview/components/circle_tab_indicator.dart';
import 'package:cricview/models/user_model.dart';
import 'package:cricview/screens/customer/customer_update_basic_form.dart';
import 'package:cricview/screens/chef/update_screens/chef_update_tabs.dart';
import 'package:cricview/screens/customer/customer_update_bank_form.dart';
import 'package:cricview/screens/customer/customer_update_address_form.dart';

class CustomerEditProfileScreen extends StatefulWidget {
  CustomerEditProfileScreen({@required this.userData});

  final User userData;

  @override
  _CustomerEditProfileScreenState createState() =>
      _CustomerEditProfileScreenState();
}

class _CustomerEditProfileScreenState extends State<CustomerEditProfileScreen>
    with SingleTickerProviderStateMixin {
  TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(vsync: this, length: CustomerUpdateTabs().tabs.length);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: CustomerUpdateTabs().tabs.length,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Text('Edit Profile'),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: List<StepTab>.generate(CustomerUpdateTabs().tabs.length,
                (index) {
              return CustomerUpdateTabs().tabs[index];
            }),
            indicatorWeight: 5.0,
            indicator: CircleTabIndicator(color: Colors.white, radius: 4),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            CustomerUpdateBasicForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
            CustomerUpdateBankForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
            CustomerUpdateAddressForm(
              tabController: _tabController,
              userData: widget.userData,
            ),
          ],
        ),
      ),
    );
  }
}
