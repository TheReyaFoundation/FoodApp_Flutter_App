import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class IntroSlide extends StatelessWidget {
  IntroSlide({this.title, this.imagePath, this.description});
  final String imagePath;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0),
              child: Image.asset(
                imagePath,
                height: pHeight * 0.55,
              ),
            ),
            SizedBox(height: 40.0),
            Text(
              title,
              textAlign: TextAlign.center,
              style: kHeadTextStyle,
            ),
            SizedBox(height: 10.0),
            Text(
              description,
              style: kSecondaryTextStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
