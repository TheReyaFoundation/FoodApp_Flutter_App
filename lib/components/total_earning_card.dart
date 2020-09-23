import 'package:flutter/material.dart';

import 'color_card.dart';

class TotalEarningCard extends StatelessWidget {
  TotalEarningCard({this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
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
                  '₹',
                  style: TextStyle(
                    fontSize: 25.0,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 5.0),
                Text(
                  '$amount',
                  style: TextStyle(
                    fontFamily: 'Calibre',
                    fontSize: 30.0,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            Text(
              'Total Earnings',
              style: TextStyle(
                fontFamily: 'Calibre-Medium',
                fontSize: screenSize.width * 0.04,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
