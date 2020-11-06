import 'package:flutter/material.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:provider/provider.dart';

import 'color_card.dart';
import 'package:easy_localization/easy_localization.dart';

class TotalEarningCard extends StatelessWidget {
  TotalEarningCard({this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    // final CountryDataModel countryDataModel =
    //     Provider.of<CountryDataModel>(context);
    final userData = Provider.of<ChefDataProvider>(context).chefData;
    return ColorCard(
      color: Color(0xff2accac),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.0, vertical: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  '${userData != null ? userData['currency'] : '...'}',
                  style: TextStyle(
                    fontSize: 25.0,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 5.0),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '$amount',
                    style: TextStyle(
                      fontFamily: 'Calibre',
                      fontSize: 30.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            Text(
              'Total Earnings'.tr(),
              style: TextStyle(
                fontFamily: 'Calibre-Medium',
                fontSize: screenSize.width * 0.035,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
