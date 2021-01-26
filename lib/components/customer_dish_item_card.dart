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
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'dart:math';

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
  var rng =  Random();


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



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentageOff = 100 - (double.parse(widget.dish.sellingPrice) / double.parse(widget.dish.price)) * 100;
    final randomRating = rng.nextDouble() *5;
    final Size screenSize = MediaQuery.of(context).size;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                        rating: randomRating,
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
                      isNonVeg:
                          widget.dish.foodType == 'non-veg' ? true : false,
                    ),
                    SizedBox(width: 14.0),
                    Container(
                      width: screenSize.width * 0.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            camelize(widget.dish.productName) ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: screenSize.width * 0.05,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87),
                          ),
                          SizedBox(height: 2.0),
                          Container(
                              height: MediaQuery.of(context).size.height / 20,
                              width: MediaQuery.of(context).size.width * 0.4,
                              child: RatingBar(
                                  initialRating: randomRating,
                                  allowHalfRating: true,
                                  itemCount: 5,
                                  itemSize: 20,
                                  ratingWidget: RatingWidget(
                                      full: Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                      ),
                                      half: Icon(
                                        Icons.star_half,
                                        color: Colors.amber,
                                      ),
                                      empty: Icon(
                                        Icons.star_outline,
                                        color: Colors.amber,
                                      )),
                                  onRatingUpdate: null)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${widget.dish.currency}',style: TextStyle(
                                color: Color(0xFF8B0000),
                              ),),
                              Text('${widget.dish.sellingPrice}',style: TextStyle(
                                fontSize: SizeConfig.blockSizeVertical * 3,
                                color: Color(0xFF8B0000),
                              ),),

                              Container(
                                // color: Colors.amber,
                                padding: const EdgeInsets.all(3.0),
                                child: Text("${widget.dish.currency} ${widget.dish.price}",
                                    style: TextStyle(decoration: TextDecoration.lineThrough,
                                        fontSize: SizeConfig.blockSizeVertical * 2,
                                        color: Colors.black
                                    )),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Text('${percentageOff.toDouble().floor()}% off',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.green
                                    ),),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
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

class StrikeThroughWidget extends StatelessWidget {
  final Widget _child;

  StrikeThroughWidget({Key key, @required Widget child})
      : this._child = child,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: _child,
      // padding: EdgeInsets.symmetric(horizontal: 8), // this line is optional to make strikethrough effect outside a text
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage('assets/images/strike_through.png'), fit: BoxFit.fitWidth),
      ),
    );
  }
}

