import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/chef/dashboard_screen/components/total_earning_card.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'dashboard_card.dart';
import 'package:easy_localization/easy_localization.dart';

class DailyOrderEarningCard extends StatelessWidget {
  DailyOrderEarningCard({@required this.orders, @required this.earning});
  final String orders;
  final String earning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20.0,
        vertical: 20.0,
      ),
      width: double.infinity,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //daily earning
          Text(
            'TODAY\'S EARNING',
            style: theme.textTheme.bodyText1.copyWith(color: kLightColor),
          ).tr(),
          SizedBox(height: 10.0),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  color: Color(0xffffa43d),
                  topText: orders ?? '0',
                  bottomText: 'Total Orders'.tr(),
                ),
              ),
              SizedBox(width: 10.0),
              Expanded(
                child: TotalEarningCard(
                  amount: earning ?? '0',
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
