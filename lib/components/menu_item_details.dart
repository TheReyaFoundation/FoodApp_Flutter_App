import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class MenuItemDetails extends StatelessWidget {
  MenuItemDetails(
      {this.title,
      this.totalQty,
      this.orderPlaced,
      this.pickedUp,
      this.orderCloseTime});

  final String title;
  final String totalQty;
  final String orderPlaced;
  final String pickedUp;
  final String orderCloseTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
      margin: EdgeInsets.only(bottom: 10.0),
      width: double.infinity,
      decoration: BoxDecoration(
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
            '$title',
            style: kMenuItemTitleStyle,
          ),
          SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Qty',
                style: kMenuItemDetailsStyle,
              ),
              Text(
                '$totalQty',
                style: kMenuItemDetailsStyle,
              ),
            ],
          ),
          SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Placed',
                style: kMenuItemDetailsStyle,
              ),
              Text(
                '$orderPlaced',
                style: kMenuItemDetailsStyle,
              ),
            ],
          ),
          SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Picked-Up',
                style: kMenuItemDetailsStyle,
              ),
              Text(
                '$pickedUp',
                style: kMenuItemDetailsStyle,
              ),
            ],
          ),
          SizedBox(height: 7.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Close Time',
                style: kMenuItemDetailsStyle,
              ),
              Text(
                '$orderCloseTime',
                style: kMenuItemDetailsStyle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
