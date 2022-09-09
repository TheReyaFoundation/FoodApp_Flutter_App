import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:month_picker_dialog_2/month_picker_dialog.dart';
import 'package:provider/provider.dart';

import '../../../../models/dashboard_model.dart';
import '../../../../providers/chef_data_provider.dart';
import '../../../../services/dashboard.dart';
import '../../../../utilities/constants.dart';

class MonthlyEarningCard extends StatefulWidget {
  const MonthlyEarningCard({
    required this.totalOrders,
    required this.totalEarning,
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

  String startDate = '';
  String endDate = DateTime.now().toIso8601String().substring(0, 10);
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    if (selectedDate == null) {
      startDate = '$currentYear-$currentMonth-01';
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userData = Provider.of<ChefDataProvider>(context).chefData;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            children: [
              Text('MONTHLY',
                      style: theme.textTheme.bodyText1!
                          .copyWith(color: kLightColor))
                  .tr(),
              const Spacer(),
              Icon(
                Icons.calendar_today,
                color: theme.primaryColor,
              ),
              const SizedBox(width: 5.0),
              InkWell(
                onTap: () {
                  showMonthPicker(
                    context: context,
                    firstDate: DateTime(DateTime.now().year - 1, 5),
                    lastDate: DateTime.now(),
                    initialDate: selectedDate,
                    locale: const Locale("en"),
                  ).then((date) {
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                      });
                      if (selectedDate.month != dateToday.month) {
                        setState(() {
                          endDate = selectedDate
                              .add(const Duration(days: 30))
                              .toIso8601String()
                              .substring(0, 10);
                        });
                        // // print(endDate);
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
                      ? '${DateFormat('MMM').format(selectedDate)} ${selectedDate.year}'
                      : '${DateFormat('MMM').format(DateTime.now())} $currentYear',
                  style: theme.textTheme.headline3!.copyWith(
                      color: theme.primaryColor, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          width: double.infinity,
          child: Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: FutureBuilder(
                future: Dashboard().getDashboardDataByRange(
                    selectedDate != null
                        ? selectedDate.toIso8601String().substring(0, 10)
                        : startDate,
                    endDate),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.data != null) {
                    DashboardModel data = snapshot.data as DashboardModel;
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Orders'.tr(),
                              style: theme.textTheme.bodyText2,
                            ),
                            Text(
                              data.totalProviderOrdersCount.toString(),
                              style: theme.textTheme.bodyText1,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Earnings'.tr(),
                              style: theme.textTheme.bodyText2,
                            ),
                            Text(
                              '${userData != null ? userData['currency'] : '...'} ${data.totalEarningOfProvider}',
                              style: theme.textTheme.bodyText1,
                            ),
                          ],
                        )
                      ],
                    );
                  } else {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                },
              ),
            ),
          ),
        )
      ],
    );
  }
}
