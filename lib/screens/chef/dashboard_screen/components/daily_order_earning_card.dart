import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../utilities/constants.dart';
import 'dashboard_card.dart';
import 'total_earning_card.dart';

class DailyOrderEarningCard extends StatelessWidget {
  const DailyOrderEarningCard(
      {super.key, required this.orders, required this.earning});
  final String orders;
  final String earning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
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
            style: theme.textTheme.bodyText1!.copyWith(color: kLightColor),
          ).tr(),
          const SizedBox(height: 10.0),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  color: const Color(0xffffa43d),
                  topText: orders,
                  bottomText: 'Total Orders'.tr(),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: TotalEarningCard(
                  amount: earning,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
