import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../components/color_card.dart';
import '../../../../providers/chef_data_provider.dart';

class TotalEarningCard extends StatelessWidget {
  const TotalEarningCard({super.key, required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // final Size screenSize = MediaQuery.of(context).size;
    final userData = Provider.of<ChefDataProvider>(context).chefData;
    return ColorCard(
      color: const Color(0xff2accac),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  '${userData != null ? userData['currency'] : '...'}',
                  style:
                      theme.textTheme.headline1!.copyWith(color: Colors.white),
                ),
                const SizedBox(width: 5.0),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(amount,
                      style: theme.textTheme.headline1!
                          .copyWith(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 5.0),
            Text(
              'Total Earnings'.tr(),
              style: theme.textTheme.headline3!.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
