import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class IntroSlide extends StatelessWidget {
  const IntroSlide(
      {super.key,
      required this.title,
      required this.imagePath,
      required this.description});
  final String imagePath;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: double.infinity,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              height: pHeight * 0.55,
            ),
          ),
          const SizedBox(height: 40.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style:
                  theme.textTheme.headline2!.copyWith(color: kChefPrimaryColor),
            ),
          ),
          const SizedBox(height: 10.0),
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
    );
  }
}
