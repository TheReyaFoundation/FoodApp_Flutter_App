import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../classes/steps_tab.dart';
import '../../../components/circle_tab_indicator.dart';
import 'chef_join_address_form.dart';
import 'chef_join_basic_form.dart';
import 'chef_join_tabs.dart';

class ChefJoinScreen extends StatefulWidget {
  const ChefJoinScreen(
      {super.key,
      required this.phoneNumber,
      required this.otp,
      this.isCustomer});

  final String phoneNumber;
  final String otp;
  final bool? isCustomer;

  @override
  State<ChefJoinScreen> createState() => _ChefJoinScreenState();
}

class _ChefJoinScreenState extends State<ChefJoinScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isCustomer = false;

  @override
  void initState() {
    super.initState();
    isCustomer = widget.isCustomer == null ? false : true;
    _tabController =
        TabController(vsync: this, length: ChefJoinTabs().tabs.length);
  }

  late bool firstStep;
  late bool secondStep;
  late bool thirdStep;
  late bool forthStep;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // onWillPop: () => showDialog<bool>(
      //   context: context,
      //   builder: (c) => AlertDialog(
      //     title: Text('Are you sure?').tr(),
      //     content: Text('Please confirm to go to previous screen').tr(),
      //     actions: [
      //       FlatButton(
      //         child: Text('Yes').tr(),
      //         onPressed: () => Navigator.pop(c, true),
      //       ),
      //       FlatButton(
      //         child: Text('No').tr(),
      //         onPressed: () => Navigator.pop(c, false),
      //       ),
      //     ],
      //   ),
      // ),
      onWillPop: () async => false,
      child: DefaultTabController(
        length: ChefJoinTabs().tabs.length,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            elevation: 0,
            centerTitle: true,
            title: const Text(
              'Join As Chef',
            ).tr(),
            bottom: TabBar(
              // onTap: (index) {
              //   _tabController.index = _tabController.previousIndex;
              // },
              controller: _tabController,
              isScrollable: true,
              tabs: List<StepTab>.generate(ChefJoinTabs().tabs.length, (index) {
                return ChefJoinTabs().tabs[index];
              }),
              indicatorWeight: 5.0,
              indicator: CircleTabIndicator(color: Colors.white, radius: 4),
            ),
          ),
          body: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: _tabController,
            children: [
              //Basic Details Form
              ChefJoinBasicForm(
                tabController: _tabController,
                phoneNumber: widget.phoneNumber,
                otp: widget.otp,
                isCustomer: isCustomer,
              ),
              ChefJoinAddressForm(
                tabController: _tabController,
                phoneNumber: widget.phoneNumber,
                isCustomer: isCustomer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
