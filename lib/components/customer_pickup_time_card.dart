import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../models/dish_model.dart';
import '../utilities/constants.dart';

class CustomerPickupTimeCard extends StatelessWidget {
  const CustomerPickupTimeCard({super.key, required this.dish});

  final DishModel dish;

  String _formattedPickUpTime() {
    String startDatTime = dish.dishSupplyStartDateTime;
    String endDateTime = dish.dishSupplyCloseDateTime;
    String startTime = startDatTime.split(',')[0];
    String endTime = endDateTime.split(',')[0];
    //////////////////////////
    var endDateUnformatted = endDateTime.split(',')[1].trim();
    var format = DateFormat('d MMMM y');
    String endDateFormatted =
        format.parse(endDateUnformatted).toString().split(' ')[0];
    /////////////////////////
    String finalData = '$startTime - $endTime $endDateFormatted';
    return finalData;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.only(
          top: 10.0, bottom: 5.0, right: 20.0, left: 20.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: kBoxShadow,
      ),
      child: Row(
        children: [
          Text(
            'Pickup Time'.toUpperCase(),
            style: TextStyle(
                fontFamily: 'Calibre',
                fontSize: screenSize.width * 0.035,
                fontWeight: FontWeight.w500,
                color: kCustomerPrimaryColor),
          ).tr(),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 5.0),
            child: Icon(
              Icons.watch_later,
              color: kCustomerPrimaryColor,
            ),
          ),
          const SizedBox(width: 10.0),
          Text(
            _formattedPickUpTime(),
            style: TextStyle(
              fontFamily: 'Calibre',
              fontSize: screenSize.width * 0.035,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
// 2 - 6 pm  |  28.08.20
