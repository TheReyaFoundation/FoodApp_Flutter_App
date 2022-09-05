import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class StepTab extends StatelessWidget {
  const StepTab({super.key, required this.stepNumber, required this.stepTitle});

  final String stepNumber;
  final String stepTitle;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        children: [
          Container(
            height: 20.0,
            width: 20.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              color: Colors.white,
            ),
            child: Center(
              child: Text(
                stepNumber,
                style: const TextStyle(
                  fontSize: 12.0,
                  color: kChefPrimaryColor,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 0),
            height: 40.0,
            child: Center(
              child: Text(
                stepTitle,
                style: const TextStyle(
                  fontFamily: 'Calibre',
                  color: Colors.white,
                  fontSize: 15.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
