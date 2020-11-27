import 'package:flutter/material.dart';
import 'package:foodapp_master/classes/steps_tab.dart';
import 'package:foodapp_master/components/circle_tab_indicator.dart';
import 'package:foodapp_master/screens/chef/chef_join_basic_form.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/chef_join_tabs.dart';
import 'chef_join_address_form.dart';
import 'chef_join_bank_form.dart';
import 'chef_join_document_form.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefJoinScreen extends StatefulWidget {
  ChefJoinScreen(
      {@required this.phoneNumber, @required this.otp, this.isCustomer});

  final String phoneNumber;
  final String otp;
  final bool isCustomer;

  @override
  _ChefJoinScreenState createState() => _ChefJoinScreenState();
}

class _ChefJoinScreenState extends State<ChefJoinScreen>
    with SingleTickerProviderStateMixin {
  TabController _tabController;
  bool isCustomer = false;

  @override
  void initState() {
    super.initState();
    isCustomer = widget.isCustomer == null ? false : true;
    _tabController =
        TabController(vsync: this, length: ChefJoinTabs().tabs.length);
  }

  final _basicForm = GlobalKey<FormState>();
  final _addressForm = GlobalKey<FormState>();
  final _documentForm = GlobalKey<FormState>();
  final _bankForm = GlobalKey<FormState>();

  bool firstStep;
  bool secondStep;
  bool thirdStep;
  bool forthStep;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Are you sure?').tr(),
          content: Text('Please confirm to go to previous screen').tr(),
          actions: [
            FlatButton(
              child: Text('Yes').tr(),
              onPressed: () => Navigator.pop(c, true),
            ),
            FlatButton(
              child: Text('No').tr(),
              onPressed: () => Navigator.pop(c, false),
            ),
          ],
        ),
      ),
      child: DefaultTabController(
        length: ChefJoinTabs().tabs.length,
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            title: Text(
              'Join As Chef',
              style: kWhiteText,
            ).tr(),
            backgroundColor: kPrimaryColor,
            iconTheme: kWhiteAppBarIconColor,
            bottom: TabBar(
              onTap: (index) {
                _tabController.index = _tabController.previousIndex;
              },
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
            physics: NeverScrollableScrollPhysics(),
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
              // ChefJoinDocumentForm(
              //   tabController: _tabController,
              // ),
              // ChefJoinBankForm(
              //   tabController: _tabController,
              //   phoneNumber: widget.phoneNumber,
              //   isCustomer: isCustomer,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
