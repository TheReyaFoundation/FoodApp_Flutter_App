import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/components/veg_non_veg_icon.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/customer/customer_dish_detail_screen.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:latlong/latlong.dart';
import 'package:strings/strings.dart';

import 'large_dish_thumbnail_box.dart';
import 'order_count_button.dart';
import 'order_time_left_text.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CustomerDishItemCard extends StatefulWidget {
  const CustomerDishItemCard(
      {@required this.dish, @required this.userLocation, this.isRefresh});

  final DishModel dish;
  final LocationData userLocation;
  final bool isRefresh;

  @override
  _CustomerDishItemCardState createState() => _CustomerDishItemCardState();
}

class _CustomerDishItemCardState extends State<CustomerDishItemCard> {
  String currency;
  bool _isRefresh = false;

  initState() {
    super.initState();
    _isRefresh = widget.isRefresh;
  }

  //calculate distance between dish and customer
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

  //chef is dish is closed
  // bool _isClosed() {
  //   DateTime timeNow = DateTime.now();
  //   var format = DateFormat("h:mma, dd MMMM yyyy");
  //   DateTime endTime = format.parse(widget.dish.orderCloseDateTime);
  //   if (timeNow.isBefore(endTime)) {
  //     return false;
  //   } else {
  //     return true;
  //   }
  // }
  //
  // //check if dish is sold out
  // bool _isSold() {
  //   int totalQty = widget.dish.servingCount;
  //   int orderSold = widget.dish.totalQuantitySold;
  //   if ((totalQty - orderSold) <= 0) {
  //     return true;
  //   } else {
  //     return false;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            // if (_isClosed() == false) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CustomerDishDetailScreen(
                    dish: widget.dish,
                  ),
                ),
              );
            // }
          },
          child: Container(
            width: screenSize.width * 0.80,
            child: Text(
              camelize(widget.dish.productName) ?? '',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: screenSize.width * 0.037,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
            ),
          ),
        ),
        SizedBox(height: 2.0),
        Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // if (_isClosed() == false) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CustomerDishDetailScreen(
                        dish: widget.dish,
                      ),
                    ),
                  );
                // }
              },
              child: Row(
                children: [
                  LargeDishThumbnailBox(
                    imagePath: widget.dish.images != null &&
                            widget.dish.images.length > 0
                        ? widget.dish.images[0]
                        : null,
                    isVeg: widget.dish.foodType == 'veg' ? true : false,
                    isNonVeg: widget.dish.foodType == 'non-veg' ? true : false,
                  ),
                  SizedBox(width: 14.0),
                  Container(
                    width: screenSize.width * 0.38,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: CustomerNameFromDish(
                                    phoneNumber: widget.dish.phoneNumber,
                                  ),
                                ),
                                SizedBox(width: 10.0),
                                Text(
                                  '${_calculateDistance()} KM',
                                  style: TextStyle(
                                    color: Color.fromRGBO(147, 159, 174, 1),
                                    fontSize: screenSize.width * 0.035,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(width: 10.0),
                                if (widget.dish.isHomeDelivery != null &&
                                    widget.dish.isHomeDelivery == 'true')
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 7.0),
                                    child: FaIcon(
                                      FontAwesomeIcons.biking,
                                      color: theme.primaryColor,
                                      size: screenSize.width * 0.03,
                                    ),
                                  )
                              ],
                            ),
                            Text("Weight - ${widget.dish.dishWeight} ${widget.dish.unitType}",
                            style: TextStyle(
                              fontSize: screenSize.width * 0.035,
                              fontWeight: FontWeight.w500,
                            ),)
                          ],
                        ),
                        // Text(
                        //   'ORDER BEFORE:',
                        //   style: TextStyle(fontSize: 6),
                        // ),
                        // Text(
                        //   '${widget.dish.orderCloseDateTime}',
                        //   style: TextStyle(fontSize: screenSize.width * 0.024),
                        // ),
                        SizedBox(height: 5.0),
                        // OrderTimeLeftText(dish: widget.dish)
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                        color: Colors.black, fontSize: screenSize.width * 0.04),
                    text:
                        '${widget.dish.currency} ${widget.dish.priceWithCommission}',
                    children: <TextSpan>[
                      TextSpan(
                        text: '\n ${widget.dish.dishPriceType}',
                        style: TextStyle(fontSize: 10.0),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 5.0),
                // if (_isSold() == false && _isClosed() == false)
                  OrderCountButton(dish: widget.dish),
                // if (_isSold() == true)
                //   Text(
                //     'Sold Out',
                //     style: TextStyle(fontSize: 10.0, color: Colors.grey),
                //   )
              ],
            ),
            SizedBox(width: 1),
          ],
        ),
      ],
    );
  }
}

class CustomerNameFromDish extends StatefulWidget {
  CustomerNameFromDish({@required this.phoneNumber});

  final String phoneNumber;

  @override
  _CustomerNameFromDishState createState() => _CustomerNameFromDishState();
}

class _CustomerNameFromDishState extends State<CustomerNameFromDish> {
  StreamController<Map> customerNameController = StreamController<Map>();

  initState() {
    super.initState();
    _getUserData(widget.phoneNumber);
  }

  void _getUserData(String chefPhone) async {
    var userDetails = await UserData().getCustomerData(phoneNumber: chefPhone);
    if (userDetails != null) {
      if (!customerNameController.isClosed) {
        customerNameController.add(userDetails['User']);
      }
    } else {
      return null;
    }
  }

  @override
  void dispose() {
    customerNameController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder(
      stream: customerNameController.stream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return SmallChip(
              label: camelize(snapshot.data['fullName']),
              color: theme.primaryColor);
        } else {
          return SpinKitThreeBounce(
            color: theme.primaryColor,
            size: 10.0,
          );
        }
      },
    );
  }
}
