import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class StepsTitle extends StatelessWidget {
  const StepsTitle(
      {super.key,
      required this.stepNumber,
      required this.title,
      this.isCompleted});

  final String stepNumber;
  final String title;
  final bool? isCompleted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 20.0,
          width: 20.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            color: (isCompleted == true) ? Colors.white : Colors.black12,
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: TextStyle(
                fontSize: 12.0,
                color:
                    (isCompleted == true) ? kChefPrimaryColor : Colors.white70,
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 5, 10, 0),
          height: 40.0,
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Calibre',
                color: (isCompleted == true) ? Colors.white : Colors.white70,
                fontSize: 15.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
