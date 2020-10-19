import 'package:flutter/material.dart';
import 'package:foodapp_master/components/referred_user_card.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/services/referral.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';

const labelTextStyle = TextStyle(
    fontFamily: 'Calibre', fontWeight: FontWeight.w500, fontSize: 18.0);

class CustomerReferralEarningScreen extends StatefulWidget {
  @override
  _CustomerReferralEarningScreenState createState() =>
      _CustomerReferralEarningScreenState();
}

class _CustomerReferralEarningScreenState
    extends State<CustomerReferralEarningScreen> {
  DateTime dateToday = DateTime.now();
  String currentMonth = DateTime.now().toIso8601String().substring(5, 7);
  String currentYear = DateTime.now().year.toString();

  String startDate;
  String endDate = DateTime.now().toIso8601String().substring(0, 10);
  DateTime selectedDate;
  CountryDataModel countryDataModel;

  @override
  void initState() {
    if (selectedDate == null) {
      startDate = '$currentYear-$currentMonth-01';
    }
    countryDataModel = context.read<CountryDataModel>();
    super.initState();
  }

  void selectStartMonth() {
    showMonthPicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 1, 5),
      lastDate: DateTime.now(),
      initialDate: selectedDate ?? DateTime.now(),
      locale: Locale("en"),
    ).then((date) {
      if (date != null) {
        setState(() {
          selectedDate = date;
        });
        if (selectedDate.month != dateToday.month) {
          setState(() {
            endDate = selectedDate
                .add(Duration(days: 30))
                .toIso8601String()
                .substring(0, 10);
          });
          print(endDate);
        } else {
          setState(() {
            endDate = selectedDate
                .add(Duration(days: dateToday.day))
                .toIso8601String()
                .substring(0, 10);
          });
        }
        // print('startDate: ${selectedDate.toIso8601String().substring(0, 10)}');
        // print('endDate: $endDate');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Referrals',
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: FutureBuilder(
        future: Referral().fetchReferredUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Select Month',
                            style: labelTextStyle,
                          ),
                          Spacer(),
                          GestureDetector(
                            onTap: () {
                              selectStartMonth();
                            },
                            child: Text(
                              selectedDate != null
                                  ? DateFormat('MMM').format(selectedDate) +
                                      ' ' +
                                      selectedDate.year.toString()
                                  : DateFormat('MMM').format(DateTime.now()) +
                                      ' ' +
                                      currentYear,
                              style: TextStyle(
                                color: kPrimaryColor,
                                fontWeight: FontWeight.w400,
                                fontSize: 16.0,
                              ),
                            ),
                          )
                        ],
                      ),
                      Divider(),
                    ],
                  ),
                  SizedBox(height: 20.0),
                  Text(
                    'All Referrals',
                    style: labelTextStyle,
                  ),
                  SizedBox(height: 20.0),
                  Column(
                    children: [
                      // ReferredUserCard(
                      //   name: 'Amit Desai',
                      //   amount: '1,297',
                      // ),
                      // Divider(),
                      // ReferredUserCard(
                      //   name: 'Kumar Arun',
                      //   amount: '1,297',
                      // ),
                    ],
                  )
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
