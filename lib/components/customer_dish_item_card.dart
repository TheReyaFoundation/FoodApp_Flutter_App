import 'package:flutter/material.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/customer/customer_dish_detail_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:latlong/latlong.dart';
import 'package:provider/provider.dart';

import 'large_dish_thumbnail_box.dart';
import 'order_count_button.dart';
import 'order_time_left_text.dart';

class CustomerDishItemCard extends StatefulWidget {
  const CustomerDishItemCard(
      {@required this.dish, @required this.userLocation});

  final DishModel dish;
  final LocationData userLocation;

  @override
  _CustomerDishItemCardState createState() => _CustomerDishItemCardState();
}

class _CustomerDishItemCardState extends State<CustomerDishItemCard> {
  String currency;

  int _calculateDistance() {
    final Distance distance = new Distance();
    double userLat = widget.userLocation.latitude;
    double userLong = widget.userLocation.longitude;
    double dishLat = double.parse(widget.dish.pickupLocation.lat);
    double dishLong = double.parse(widget.dish.pickupLocation.long);

    final double km = distance.as(LengthUnit.Kilometer,
        new LatLng(userLat, userLong), new LatLng(dishLat, dishLong));
    return km.round();
  }

  bool _isClosed() {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(widget.dish.orderCloseDateTime);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  bool _isSold() {
    int totalQty = widget.dish.servingCount;
    int orderSold = widget.dish.totalQuantitySold;
    if ((totalQty - orderSold) == 0) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final CountryDataModel currencyModel =
        Provider.of<CountryDataModel>(context);
    return GestureDetector(
      onTap: () {
        if (_isClosed() == false) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CustomerDishDetailScreen(
                dish: widget.dish,
              ),
            ),
          );
        }
      },
      child: Row(
        children: [
          LargeDishThumbnailBox(
            imagePath:
                widget.dish.images != null && widget.dish.images.length > 0
                    ? widget.dish.images[0]
                    : null,
            isVeg: widget.dish.foodType == 'veg' ? true : false,
            isNonVeg: widget.dish.foodType == 'non-veg' ? true : false,
          ),
          SizedBox(width: 14.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(
                  widget.dish.productName ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: kDishTitleTextStyle,
                ),
              ),
              Text(
                '${_calculateDistance()} KM',
                style: kSecondaryLabelStyle,
              ),
              Text(
                'ORDER BEFORE: ${widget.dish.orderCloseDateTime}',
                style: TextStyle(fontSize: 7),
              ),
              SizedBox(height: 5.0),
              OrderTimeLeftText(dish: widget.dish)
            ],
          ),
          Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(color: Colors.black, fontSize: 15.0),
                  text:
                      '${currencyModel != null ? currencyModel.currency : ''} ${widget.dish.priceWithCommission}',
                  children: <TextSpan>[
                    TextSpan(
                        text: '\n per serve', style: TextStyle(fontSize: 10.0))
                  ],
                ),
              ),
              SizedBox(height: 5.0),
              if (_isSold() == false && _isClosed() == false)
                OrderCountButton(dish: widget.dish),
              if (_isSold() == true)
                Text(
                  'Sold Out',
                  style: TextStyle(fontSize: 10.0, color: Colors.grey),
                )
            ],
          ),
          SizedBox(width: 1),
        ],
      ),
    );
  }
}
