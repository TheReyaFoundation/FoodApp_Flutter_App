import 'package:flutter/material.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/customer/customer_dish_detail_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:latlong/latlong.dart';

import 'large_dish_thumbnail_box.dart';
import 'order_count_button.dart';
import 'order_time_left_text.dart';

class CustomerDishItemCard extends StatelessWidget {
  const CustomerDishItemCard(
      {@required this.dish, @required this.userLocation});

  final DishModel dish;
  final LocationData userLocation;

  int _calculateDistance() {
    final Distance distance = new Distance();
    double userLat = userLocation.latitude;
    double userLong = userLocation.longitude;
    double dishLat = double.parse(dish.pickupLocation.lat);
    double dishLong = double.parse(dish.pickupLocation.long);

    final double km = distance.as(LengthUnit.Kilometer,
        new LatLng(userLat, userLong), new LatLng(dishLat, dishLong));
    return km.round();
  }

  bool _isClosed() {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(dish.dishSupplyCloseDateTime);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () {
        if (_isClosed() == false) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CustomerDishDetailScreen(
                dish: dish,
              ),
            ),
          );
        }
      },
      child: Row(
        children: [
          LargeDishThumbnailBox(
            imagePath: dish.images != null && dish.images.length > 0
                ? dish.images[0]
                : null,
            isVeg: dish.foodType == 'veg' ? true : false,
            isNonVeg: dish.foodType == 'non-veg' ? true : false,
          ),
          SizedBox(width: 14.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: pWidth - 250.0,
                child: Text(
                  dish.productName ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: kDishTitleTextStyle,
                ),
              ),
              Text(
                '${_calculateDistance()} KM',
                style: kSecondaryLabelStyle,
              ),
              SizedBox(height: 5.0),
              OrderTimeLeftText(dish: dish)
            ],
          ),
          Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Row(
              //   children: [
              //     Padding(
              //       padding: EdgeInsets.only(bottom: 5.0),
              //       child: Icon(
              //         Icons.star,
              //         color: kRatingIconColor,
              //         size: 20.0,
              //       ),
              //     ),
              //     SizedBox(width: 2.0),
              //     Text(
              //       '3.5',
              //       style: kPrimaryLabelStyle,
              //     )
              //   ],
              // ),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(color: Colors.black, fontSize: 15.0),
                  text: '₹ ${dish.price}',
                  children: <TextSpan>[
                    TextSpan(
                        text: '\n per serve', style: TextStyle(fontSize: 10.0))
                  ],
                ),
              ),
              SizedBox(height: 5.0),
              _isClosed() == false ? OrderCountButton(dish: dish) : Container(),
            ],
          ),
          SizedBox(width: 1),
        ],
      ),
    );
  }
}
