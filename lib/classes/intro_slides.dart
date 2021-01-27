import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class IntroSlide extends StatelessWidget {
  IntroSlide({this.title, this.imagePath, this.description});
  final String imagePath;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                height: pHeight * 0.70,
              ),
            ),
            SizedBox(height: 40.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style:
                    theme.textTheme.headline2.copyWith(color: kChefPrimaryColor),
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                description,
                style: theme.textTheme.subtitle2,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
