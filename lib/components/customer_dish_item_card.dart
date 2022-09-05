import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:stringr/stringr.dart';
import 'package:latlong2/latlong.dart';
import '../models/dish_model.dart';
import '../screens/customer/customer_dish_detail_screen.dart';
import '../services/user_data.dart';
import 'large_dish_thumbnail_box.dart';
import 'order_count_button.dart';
import 'order_time_left_text.dart';
import 'small_chip.dart';
import 'veg_non_veg_icon.dart';

class CustomerDishItemCard extends StatefulWidget {
  const CustomerDishItemCard({
    super.key,
    required this.dish,
    required this.userLocation,
    this.isRefresh,
  });

  final DishModel dish;
  final LocationData? userLocation;
  final bool? isRefresh;

  @override
  State<CustomerDishItemCard> createState() => _CustomerDishItemCardState();
}

class _CustomerDishItemCardState extends State<CustomerDishItemCard> {
  late String currency;
  // bool _isRefresh = false;

  @override
  initState() {
    super.initState();
    // _isRefresh = widget.isRefresh;
  }

  //calculate distance between dish and customer
  int _calculateDistance() {
    const Distance distance = Distance();
    double? userLat = widget.userLocation?.latitude;
    double? userLong = widget.userLocation?.longitude;
    double dishLat = double.parse(widget.dish.pickupLocation.lat);
    double dishLong = double.parse(widget.dish.pickupLocation.long);
    if (userLat is double && userLong is double) {
      final double km = distance.as(LengthUnit.Kilometer,
          LatLng(userLat, userLong), LatLng(dishLat, dishLong));
      return km.round();
    }
    return 0;
  }

  //chef is dish is closed
  bool _isClosed() {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(widget.dish.orderCloseDateTime ?? '');
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  //check if dish is sold out
  bool _isSold() {
    int totalQty = widget.dish.servingCount;
    int orderSold = widget.dish.totalQuantitySold;
    if ((totalQty - orderSold) <= 0) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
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
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: SizedBox(
                  width: 15.0,
                  height: 15.0,
                  child: VegNonVegIcon(
                    isVeg: widget.dish.foodType == 'veg' ? true : false,
                  ),
                ),
              ),
              const SizedBox(width: 5.0),
              SizedBox(
                width: screenSize.width * 0.80,
                child: Text(
                  widget.dish.productName.camelCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: screenSize.width * 0.037,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2.0),
        Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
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
                    imagePath: (widget.dish.images.isNotEmpty)
                        ? widget.dish.images[0]
                        : '',
                    isVeg: widget.dish.foodType == 'veg' ? true : false,
                    isNonVeg: widget.dish.foodType == 'non-veg' ? true : false,
                    key: UniqueKey(),
                  ),
                  const SizedBox(width: 14.0),
                  SizedBox(
                    width: screenSize.width * 0.38,
                    child: Column(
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
                            const SizedBox(width: 10.0),
                            Text(
                              '${_calculateDistance()} KM',
                              style: TextStyle(
                                color: const Color.fromRGBO(147, 159, 174, 1),
                                fontSize: screenSize.width * 0.035,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            if (widget.dish.isHomeDelivery != null &&
                                widget.dish.isHomeDelivery == 'true')
                              Padding(
                                padding: const EdgeInsets.only(bottom: 7.0),
                                child: FaIcon(
                                  FontAwesomeIcons.personBiking,
                                  color: theme.primaryColor,
                                  size: screenSize.width * 0.03,
                                ),
                              )
                          ],
                        ),
                        const Text(
                          'ORDER BEFORE:',
                          style: TextStyle(fontSize: 6),
                        ),
                        Text(
                          '${widget.dish.orderCloseDateTime}',
                          style: TextStyle(fontSize: screenSize.width * 0.024),
                        ),
                        const SizedBox(height: 5.0),
                        OrderTimeLeftText(dish: widget.dish)
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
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
                        style: const TextStyle(fontSize: 10.0),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 5.0),
                if (_isSold() == false && _isClosed() == false)
                  OrderCountButton(dish: widget.dish),
                if (_isSold() == true)
                  const Text(
                    'Sold Out',
                    style: TextStyle(fontSize: 10.0, color: Colors.grey),
                  )
              ],
            ),
            const SizedBox(width: 1),
          ],
        ),
      ],
    );
  }
}

class CustomerNameFromDish extends StatefulWidget {
  const CustomerNameFromDish({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  State<CustomerNameFromDish> createState() => _CustomerNameFromDishState();
}

class _CustomerNameFromDishState extends State<CustomerNameFromDish> {
  StreamController<Map> customerNameController = StreamController<Map>();

  @override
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
              label: (snapshot.data as Map)['fullName'].toString().camelCase(),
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
