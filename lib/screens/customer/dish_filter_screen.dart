import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_count_button.dart';
import 'package:foodapp_master/utilities/constants.dart';

class DishFilterScreen extends StatefulWidget {
  @override
  _DishFilterScreenState createState() => _DishFilterScreenState();
}

class _DishFilterScreenState extends State<DishFilterScreen> {
  bool _isOnlyVeg = false;

  int km = 5;

  void _filter() {
    Map filterData = {
      'isVegOnly': _isOnlyVeg,
      'km': km,
    };
    Navigator.pop(context, filterData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Filter Dish'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Food Type',
                      style: kSecondaryLabelStyle,
                    ),
                    Text(
                      'Veg Only',
                      style: kHeadTextStyle,
                    ),
                  ],
                ),
                Spacer(),
                Switch(
                  value: _isOnlyVeg,
                  onChanged: (val) {
                    setState(() {
                      _isOnlyVeg = val;
                    });
                  },
                ),
              ],
            ),
            CustomDivider(),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Distance',
                      style: kSecondaryLabelStyle,
                    ),
                    Text(
                      'By Location',
                      style: kHeadTextStyle,
                    ),
                  ],
                ),
                Spacer(),
                ValueSelectorButton(
                  value: km,
                  suffixText: 'KM',
                  onDecrease: () {
                    setState(() {
                      if (km > 1) {
                        km--;
                      }
                    });
                  },
                  onIncrease: () {
                    setState(() {
                      km++;
                    });
                  },
                ),
              ],
            ),
            CustomDivider(),
            SizedBox(height: 20.0),
            LargeButton(
              onPressed: _filter,
              text: 'FILTER',
              color: kCustomerPrimaryColor,
            )
          ],
        ),
      ),
    );
  }
}

class CustomDivider extends StatelessWidget {
  const CustomDivider({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.0),
      child: Divider(),
    );
  }
}

class ValueSelectorButton extends StatelessWidget {
  ValueSelectorButton({
    @required this.value,
    this.suffixText,
    @required this.onIncrease,
    @required this.onDecrease,
  });
  final int value;
  final String suffixText;
  final Function onIncrease;
  final Function onDecrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 0.5),
          borderRadius: BorderRadius.circular(5.0)),
      child: Row(
        children: [
          InkWell(
            onTap: onDecrease,
            child: Container(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.remove,
                size: 16.0,
                color: Colors.red,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(width: 0.5))),
            child: Text(
              '${value.toString()} $suffixText',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          InkWell(
            onTap: onIncrease,
            child: Container(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.add,
                size: 16.0,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
