import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../models/dish_model.dart';

class MenuItemDetails extends StatelessWidget {
  const MenuItemDetails(
      {
      required this.title,
      required this.totalQty,
      required this.orderPlaced,
      required this.pickedUp,
      required this.orderCloseTime,
      required this.dish});

  final String title;
  final String totalQty;
  final String orderPlaced;
  final String pickedUp;
  final String orderCloseTime;
  final DishModel dish;

  //calculates time left to order for a dish
  String _calculateTimeLeft() {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    var supplyEndTime = format.parse(dish.orderCloseDateTime!);
    var timeRemaining = supplyEndTime.difference(timeNow).toString().split(':');
    String rHour = timeRemaining[0];
    String rMinute = timeRemaining[1];
    String formattedTimeLeft = '$rHour:$rMinute';
    return formattedTimeLeft;
  }

//if time left in minus then closed
  bool isClosed() {
    String timeLeft = _calculateTimeLeft();
    if (timeLeft.contains('-')) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
      margin: const EdgeInsets.only(bottom: 10.0),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Colors.black12,
              blurRadius: 10.0,
              offset: Offset(0.0, 0.70))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dish.productName,
            style: theme.textTheme.bodyText1,
          ),
          const SizedBox(height: 5.0),
          RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: <TextSpan>[
                const TextSpan(
                    text: 'Created On: ',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 10.0)),
                TextSpan(
                    text:
                        DateFormat.yMEd().add_jms().format(dish.createdAt),
                    style: const TextStyle(fontSize: 10.0)),
              ],
            ),
          ),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Qty',
                style: theme.textTheme.headline3,
              ).tr(),
              Text(
                totalQty,
                style: theme.textTheme.headline3,
              ),
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Placed',
                style: theme.textTheme.headline3,
              ).tr(),
              Text(
                orderPlaced,
                style: theme.textTheme.headline3,
              ),
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Picked-Up',
                style: theme.textTheme.headline3,
              ).tr(),
              Text(
                pickedUp,
                style: theme.textTheme.headline3,
              ),
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Close Time',
                style: theme.textTheme.headline3,
              ).tr(),
              isClosed() != true
                  ? Text(
                      orderCloseTime,
                      style: theme.textTheme.headline3,
                    )
                  : Text(
                      'Closed',
                      style:
                          theme.textTheme.headline3!.copyWith(color: Colors.red),
                    ),
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Supply Start Time',
                style: theme.textTheme.headline3,
              ).tr(),
              Text(
                dish.dishSupplyStartDateTime,
                style: theme.textTheme.headline3,
              )
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Supply Close Time',
                style: theme.textTheme.headline3,
              ).tr(),
              Text(
                dish.dishSupplyCloseDateTime,
                style: theme.textTheme.headline3,
              )
            ],
          ),
        ],
      ),
    );
  }
}
