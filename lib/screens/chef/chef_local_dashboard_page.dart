import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/daily_order_earning_card.dart';
import 'package:foodapp_master/components/large_icon_button.dart';
import 'package:foodapp_master/components/monthly_earning_card.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dashboard_model.dart';
import 'package:foodapp_master/services/dashboard.dart';
import 'package:provider/provider.dart';

class ChefLocalDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: FutureBuilder(
        future: Dashboard().getTodayDashboardData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.data != null) {
            DashboardModel data = snapshot.data;

            return Container(
              child: Column(
                children: [
                  SizedBox(height: 5.0),
                  //today's details
                  DailyOrderEarningCard(
                    orders: data.totalProviderOrdersCount.toString(),
                    earning: data.totalEarningOfProvider.toString(),
                  ),
                  SizedBox(height: 10.0),
                  //monthly earning
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 15.0,
                    ),
                    child: MonthlyEarningCard(
                      totalOrders: '0020',
                      totalEarning: '',
                    ),
                  ),
                  //button
                  SizedBox(height: 30.0),
                  // LargeIconButton(
                  //     text: 'EXPORT', icon: Icons.forward, onPressed: () {}),
                  SizedBox(height: 50.0)
                ],
              ),
            );
          } else {
            return Center(
              child: Column(
                children: [
                  SizedBox(height: 50.0),
                  CircularProgressIndicator(),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
