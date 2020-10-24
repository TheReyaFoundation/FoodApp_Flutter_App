import 'package:flutter/material.dart';
import 'package:foodapp_master/components/referred_user_card.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/services/referral.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

const labelTextStyle = TextStyle(
    fontFamily: 'Calibre', fontWeight: FontWeight.w500, fontSize: 18.0);

class CustomerReferralEarningScreen extends StatefulWidget {
  @override
  _CustomerReferralEarningScreenState createState() =>
      _CustomerReferralEarningScreenState();
}

class _CustomerReferralEarningScreenState
    extends State<CustomerReferralEarningScreen> {
  DateFormat formatDate = DateFormat('yyyy-MM-dd');
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _lastDate = DateTime.now();
  CountryDataModel countryDataModel;

  @override
  Widget build(BuildContext context) {
    countryDataModel = context.watch<CountryDataModel>();
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Referrals'.tr(),
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: FutureBuilder(
        future: Referral().fetchReferredUsers(
            startDate: formatDate.format(_startDate),
            lastDate: formatDate.format(_lastDate)),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            var data = snapshot.data;
            return Container(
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
                            ).tr(),
                            SizedBox(height: 10.0),
                            Text(
                              '${countryDataModel.currency} ${data['earnings']['totalReferralEarningTillDate']}',
                              style: kHeadTextStyle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Time Duration',
                        style: labelTextStyle,
                      ).tr(),
                      Divider(),
                      Row(
                        children: [
                          Text('From'),
                          Spacer(),
                          InkWell(
                            onTap: () {
                              showDatePicker(
                                context: context,
                                initialDate: _startDate ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              ).then((value) {
                                setState(() {
                                  _startDate = value;
                                });
                              });
                            },
                            child: Row(
                              children: [
                                Icon(
                                  Icons.date_range,
                                  color: kPrimaryColor,
                                ),
                                SizedBox(width: 5.0),
                                Text(
                                  formatDate.format(_startDate) ?? '',
                                  style:
                                      TextStyle(color: kCustomerPrimaryColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Divider(),
                      Row(
                        children: [
                          Text('To'),
                          Spacer(),
                          InkWell(
                            onTap: () {
                              showDatePicker(
                                context: context,
                                initialDate: _lastDate ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              ).then((value) {
                                setState(() {
                                  _lastDate = value;
                                });
                              });
                            },
                            child: Row(
                              children: [
                                Icon(
                                  Icons.date_range,
                                  color: kPrimaryColor,
                                ),
                                SizedBox(width: 5.0),
                                Text(
                                  formatDate.format(_lastDate) ?? '',
                                  style:
                                      TextStyle(color: kCustomerPrimaryColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  SizedBox(height: 30.0),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 5.0,
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'EARNINGS',
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: kCustomerPrimaryColor,
                                      fontFamily: 'Calibre',
                                      fontWeight: FontWeight.w500),
                                ).tr(),
                                SizedBox(height: 10.0),
                                Text(
                                  '${countryDataModel.currency} ${data['earnings']['totalReferralEarning']}',
                                  style: kHeadTextStyle,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Card(
                          elevation: 5.0,
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PAID',
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: kCustomerPrimaryColor,
                                      fontFamily: 'Calibre',
                                      fontWeight: FontWeight.w500),
                                ).tr(),
                                SizedBox(height: 10.0),
                                Text(
                                  '${countryDataModel.currency} ${data['earnings']['totalReferralPaid']}',
                                  style: kHeadTextStyle,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 30.0),
                  Text(
                    'All Referrals',
                    style: labelTextStyle,
                  ).tr(),
                  SizedBox(height: 20.0),
                  if (data['earnings']['referredUsers'].length > 0)
                    Column(
                      children: List.generate(
                        data['earnings']['referredUsers'].length,
                        (index) => ReferredUserCard(
                          name:
                              '${data['earnings']['referredUsers'][index]['userName']}',
                          amount:
                              '${data['earnings']['referredUsers'][index]['totalReferralAmount']}',
                        ),
                      ),
                    ),
                ],
              ),
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
