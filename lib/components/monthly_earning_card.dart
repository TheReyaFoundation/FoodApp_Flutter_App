import 'package:flutter/material.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dashboard_model.dart';
import 'package:foodapp_master/services/dashboard.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class MonthlyEarningCard extends StatefulWidget {
  MonthlyEarningCard({
    @required this.totalOrders,
    @required this.totalEarning,
  });

  final String totalOrders;
  final String totalEarning;

  @override
  _MonthlyEarningCardState createState() => _MonthlyEarningCardState();
}

class _MonthlyEarningCardState extends State<MonthlyEarningCard> {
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

  @override
  Widget build(BuildContext context) {
    return countryDataModel != null
        ? Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0),
                child: Row(
                  children: [
                    Text(
                      'MONTHLY',
                      style: kDashboardHeadingTextStyle,
                    ).tr(),
                    Spacer(),
                    Icon(
                      Icons.calendar_today,
                      color: kPrimaryColor,
                    ),
                    SizedBox(width: 5.0),
                    InkWell(
                      onTap: () {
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
                          }
                        });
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
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                width: double.infinity,
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: FutureBuilder(
                      future: Dashboard().getDashboardDataByRange(
                          selectedDate != null
                              ? selectedDate.toIso8601String().substring(0, 10)
                              : startDate,
                          endDate),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done &&
                            snapshot.data != null) {
                          DashboardModel data = snapshot.data;
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Orders'.tr(),
                                    style: TextStyle(
                                      fontFamily: 'Calibre',
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    data.totalProviderOrdersCount.toString(),
                                    style: TextStyle(
                                      fontFamily: 'Calibre',
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Earnings'.tr(),
                                    style: TextStyle(
                                      fontFamily: 'Calibre',
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    '${countryDataModel?.currency} ${data.totalEarningOfProvider}',
                                    style: TextStyle(
                                      fontFamily: 'Calibre',
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          );
                        } else {
                          return Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                    ),
                  ),
                ),
              )
            ],
          )
        : Center(
            child: CircularProgressIndicator(),
          );
  }
}
