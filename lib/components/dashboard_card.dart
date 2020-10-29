import 'package:flutter/material.dart';

import 'color_card.dart';

class DashboardCard extends StatelessWidget {
  DashboardCard({this.color, this.topText, this.bottomText});

  final Color color;
  final String topText;
  final String bottomText;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return ColorCard(
      color: color,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.0, vertical: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$topText',
              style: TextStyle(
                fontFamily: 'Calibre',
                fontSize: 30.0,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 20.0),
            Text(
              '$bottomText',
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
