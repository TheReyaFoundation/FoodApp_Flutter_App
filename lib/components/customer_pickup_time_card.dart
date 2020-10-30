import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerPickupTimeCard extends StatelessWidget {
  const CustomerPickupTimeCard({@required this.dish});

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
      padding: EdgeInsets.only(top: 10.0, bottom: 5.0, right: 20.0, left: 20.0),
      decoration: BoxDecoration(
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
          Spacer(),
          Padding(
            padding: EdgeInsets.only(bottom: 5.0),
            child: Icon(
              Icons.watch_later,
              color: kCustomerPrimaryColor,
            ),
          ),
          SizedBox(width: 10.0),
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
