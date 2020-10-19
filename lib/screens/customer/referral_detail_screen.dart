import 'package:flutter/material.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';

const labelTextStyle = TextStyle(
    fontFamily: 'Calibre', fontWeight: FontWeight.w500, fontSize: 18.0);

class ReferralDetailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    CountryDataModel countryDataModel = context.watch<CountryDataModel>();
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Referrals',
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              child: Card(
                elevation: 5.0,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL REFERRAL EARNINGS',
                        style: TextStyle(
                            fontSize: 16.0,
                            color: kCustomerPrimaryColor,
                            fontFamily: 'Calibre',
                            fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 10.0),
                      Text(
                        '${countryDataModel.currency} 0',
                        style: kHeadTextStyle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 30.0),
            Text(
              'All Referrals',
              style: labelTextStyle,
            ),
            SizedBox(height: 20.0),
            Column(
              children: [
                // Container(
                //   height: 50.0,
                //   child: ListTile(
                //     contentPadding: EdgeInsets.symmetric(vertical: 2.0),
                //     leading:
                //         Icon(Icons.date_range, color: kCustomerPrimaryColor),
                //     title: Text('15 Sept 2020'),
                //     trailing: Text(
                //       '${countryDataModel.currency} 250',
                //       style: TextStyle(color: kCustomerPrimaryColor),
                //     ),
                //   ),
                // ),
                // Container(
                //   height: 50.0,
                //   child: ListTile(
                //     contentPadding: EdgeInsets.symmetric(vertical: 2.0),
                //     leading:
                //         Icon(Icons.date_range, color: kCustomerPrimaryColor),
                //     title: Text('15 Sept 2020'),
                //     trailing: Text(
                //       '${countryDataModel.currency} 250',
                //       style: TextStyle(color: kCustomerPrimaryColor),
                //     ),
                //   ),
                // ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
