import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/daily_order_earning_card.dart';
import 'package:foodapp_master/components/large_icon_button.dart';
import 'package:foodapp_master/components/monthly_earning_card.dart';

class ChefGlobalDashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          children: [
            SizedBox(height: 5.0),
            //today's details
            DailyOrderEarningCard(
              orders: '1500',
              earning: '55,600',
            ),
            SizedBox(height: 10.0),
            //monthly earning
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 15.0,
              ),
              child: MonthlyEarningCard(
                totalOrders: '1500',
                totalEarning: '55,000',
              ),
            ),
            //button
            SizedBox(height: 30.0),
            LargeIconButton(
                text: 'EXPORT', icon: Icons.forward, onPressed: () {}),
            SizedBox(height: 50.0)
          ],
        ),
      ),
    );
  }
}
