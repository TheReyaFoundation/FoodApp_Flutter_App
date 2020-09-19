import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class MonthlyEarningCard extends StatelessWidget {
  MonthlyEarningCard({
    @required this.totalOrders,
    @required this.totalEarning,
  });

  final String totalOrders;
  final String totalEarning;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            children: [
              Text(
                'MONTHLY',
                style: kDashboardHeadingTextStyle,
              ),
              Spacer(),
              Icon(
                Icons.calendar_today,
                color: kPrimaryColor,
              ),
              SizedBox(width: 5.0),
              Text(
                '12 June - 10 July',
                style: TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w400,
                  fontSize: 16.0,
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
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Orders',
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        totalOrders ?? '',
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Earnings',
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '₹ $totalEarning',
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        )
      ],
    );
  }
}
