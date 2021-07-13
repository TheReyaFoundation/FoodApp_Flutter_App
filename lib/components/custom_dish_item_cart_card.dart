import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:cricview/components/small_chip.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/screens/customer/customer_dish_detail_screen.dart';
import 'package:cricview/services/user_data.dart';
import 'package:location/location.dart';

// import 'package:latlong/latlong.dart';
import 'package:strings/strings.dart';
import 'large_dish_thumbnail_box.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cricview/utilities/size_config.dart';
import 'dart:math';
import 'package:cricview/components/custom_stepper.dart';
import 'package:cricview/providers/cart_data.dart';
import 'package:provider/provider.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cricview/services/provide_image.dart';

class CustomerDishCartItemCard extends StatefulWidget {
  const CustomerDishCartItemCard(Key key,
      {@required this.dish, @required this.userLocation, this.isRefresh})
      : super(key: key);

  final DishModel dish;
  final LocationData userLocation;
  final bool isRefresh;

  @override
  _CustomerDishCartItemCardState createState() =>
      _CustomerDishCartItemCardState();
}

class _CustomerDishCartItemCardState extends State<CustomerDishCartItemCard> {
  String currency;

  // bool _isRefresh = false;
  var rng = Random();
  int itemRemaining = 2;

  String url = '';

  @override
  void initState() {
    super.initState();
    itemRemaining = widget.dish.servingCount - widget.dish.totalQuantitySold;
    print('total left $itemRemaining');
    // _isRefresh = widget.isRefresh;
    getImage();
    // print('widget.dish.images ${widget.dish.images}');
    // print("widget.dish.images[0] ${widget.dish.images[0]}");
  }

  //calculate distance between dish and customer
  // int _calculateDistance() {
  //   final Distance distance = new Distance();
  //   double userLat = widget.userLocation.latitude;
  //   double userLong = widget.userLocation.longitude;
  //   double dishLat = double.parse(widget.dish.pickupLocation.lat);
  //   double dishLong = double.parse(widget.dish.pickupLocation.long);
  //
  //   final double km = distance.as(LengthUnit.Kilometer,
  //       new LatLng(userLat, userLong), new LatLng(dishLat, dishLong));
  //   return km.round();
  // }

  getImage() async {
    ProvideImage provideImage = ProvideImage();
    url = await provideImage.getImageUrl(widget.dish.images[0]);
    print('image: $url');
    if (this.mounted) setState(() {});
  }

  @override
  void dispose() {
    print("disposed customer history dish");
    super.dispose();
  }

  int _getAddedItemCount(DishModel dish) {
    Map cart = context.read<CartData>().cart;
    if (cart != null && cart.length > 0) {
      var cartItems = cart.values;
      for (Map dishItem in cartItems) {
        if (dishItem['dish'].productOfferingId == dish.productOfferingId) {
          return dishItem['count'];
        }
      }
      return 0;
    } else {
      return 0;
    }
  }

  void _addToCart(DishModel dish) {
    // itemRemaining = dish.servingCount - dish.totalQuantitySold;
    int _count = _getAddedItemCount(dish);
    if (_count + 1 <= itemRemaining) {
      // if (_canAddDish(dish)) {
      context.read<CartData>().addToCart(dish: dish);
      Toast.show('Item added'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
      // } else {
      //   Toast.show(
      //       'Can\'t add to cart as the supply time is different. Please try again after purchasing the previous item'
      //           .tr(),
      //       context,
      //       duration: Toast.LENGTH_LONG);
      // }
    } else {
      Toast.show('Out of stock'.tr(), context, duration: Toast.LENGTH_LONG);
    }
  }

  void _deleteSingleItem(screenContext) {
    showDialog<void>(
      context: screenContext,
      barrierDismissible: false, // user must tap button!
      builder: (screenContext) {
        return ChangeNotifierProvider(
          create: (screenContext) => CartData(),
          child: AlertDialog(
            title: Text('Are you sure?').tr(),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text('If confirmed this item will be removed from the cart.'),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel').tr(),
                onPressed: () {
                  Navigator.of(screenContext).pop();
                },
              ),
              TextButton(
                child: Text('Confirm').tr(),
                onPressed: () {
                  context.read<CartData>().removeSingleDishData(widget.dish);
                  Navigator.of(screenContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartData>();
    Map cartItem = cart.cart;
    int itemsAdded = cartItem[widget.dish.productOfferingId]['count'];
    print('CustomerDishHistoryItemCard called');
    print(widget.dish.pickedQuantity);
    print(widget.dish.productName);
    print(widget.dish.totalQuantitySold);
    print(itemsAdded);
    // final theme = Theme.of(context);
    final percentageOff = 100 -
        (double.parse(widget.dish.sellingPrice) /
                double.parse(widget.dish.price)) *
            100;
    final randomRating = 3.5; //rng.nextDouble() *5;
    final Size screenSize = MediaQuery.of(context).size;
    // return Material(
    //   color: Colors.grey[200],
    //   borderRadius: BorderRadius.circular(15.0),
    //   elevation: 2.0,
    //   child: GestureDetector(
    //     // key: Key(widget.dish.productName),
    //     behavior: HitTestBehavior.opaque,
    //     onTap: () {
    //       Navigator.push(
    //         context,
    //         MaterialPageRoute(
    //           builder: (context) => CustomerDishDetailScreen(
    //             dish: widget.dish,
    //           ),
    //         ),
    //       );
    //       // }
    //     },
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         Row(
    //           children: [
    //             GestureDetector(
    //               behavior: HitTestBehavior.opaque,
    //               onTap: () {
    //                 // if (_isClosed() == false) {
    //                 Navigator.push(
    //                   context,
    //                   MaterialPageRoute(
    //                     builder: (context) => CustomerDishDetailScreen(
    //                       dish: widget.dish,
    //                       rating: randomRating,
    //                     ),
    //                   ),
    //                 );
    //                 // }
    //               },
    //               child: Container(
    //                 child: Row(
    //                   crossAxisAlignment: CrossAxisAlignment.center,
    //                   mainAxisAlignment: MainAxisAlignment.center,
    //                   children: [
    //                     LargeDishThumbnailBox(
    //                       key: Key('Large' + widget.dish.productName),
    //                       imagePath: widget.dish.images != null &&
    //                               widget.dish.images.length > 0
    //                           ? widget.dish.images[0]
    //                           : null,
    //                       isVeg: widget.dish.foodType == 'veg' ? true : false,
    //                       isNonVeg:
    //                           widget.dish.foodType == 'non-veg' ? true : false,
    //                       height: 0.35,
    //                     ),
    //                     // (url != '')
    //                     //     ? CachedNetworkImage(
    //                     //         key: Key(widget.dish.productName + 's'),
    //                     //         width: screenSize.width * 0.35,
    //                     //         height: screenSize.width * 0.4,
    //                     //         imageUrl: url,
    //                     //         useOldImageOnUrlChange: false,
    //                     //         fit: BoxFit.cover,
    //                     //         placeholder: (context, url) => Container(
    //                     //             child: Center(
    //                     //                 child: SizedBox(
    //                     //                     // width: ,
    //                     //                     // height: 50,
    //                     //                     child: CircularProgressIndicator()))),
    //                     //         // errorWidget: (context, url, error) =>
    //                     //         //     Icon(Icons.error),
    //                     //       )
    //                     //     : Image.asset(
    //                     //         'assets/images/loading-dish-image-customer.png',
    //                     //         width: screenSize.width * 0.35,
    //                     //         height: screenSize.width * 0.4,
    //                     //       ),
    //
    //                     SizedBox(width: 14.0),
    //                     Container(
    //                       width: screenSize.width * 0.5,
    //                       child: Column(
    //                         crossAxisAlignment: CrossAxisAlignment.start,
    //                         mainAxisAlignment: MainAxisAlignment.start,
    //                         children: [
    //                           SizedBox(height: 8.0),
    //                           Text(
    //                             camelize(widget.dish.productName) ?? '',
    //                             overflow: TextOverflow.ellipsis,
    //                             style: TextStyle(
    //                                 fontSize: screenSize.width * 0.05,
    //                                 fontWeight: FontWeight.w500,
    //                                 color: Colors.black87),
    //                           ),
    //                           Container(
    //                               height:
    //                                   MediaQuery.of(context).size.height / 23,
    //                               width:
    //                                   MediaQuery.of(context).size.width * 0.4,
    //                               child: RatingBar(
    //                                   initialRating: 3.5,
    //                                   allowHalfRating: true,
    //                                   itemCount: 5,
    //                                   itemSize: 20,
    //                                   ratingWidget: RatingWidget(
    //                                       full: Icon(
    //                                         Icons.star,
    //                                         color: Colors.amber,
    //                                       ),
    //                                       half: Icon(
    //                                         Icons.star_half,
    //                                         color: Colors.amber,
    //                                       ),
    //                                       empty: Icon(
    //                                         Icons.star_outline,
    //                                         color: Colors.amber,
    //                                       )),
    //                                   onRatingUpdate: null)),
    //                           Row(
    //                             children: [
    //                               Text(
    //                                 '${widget.dish.currency}',
    //                                 style: TextStyle(
    //                                   color: Color(0xFF8B0000),
    //                                 ),
    //                               ),
    //                               SizedBox(
    //                                 width: 3,
    //                               ),
    //                               Text(
    //                                 '${widget.dish.sellingPrice}',
    //                                 style: TextStyle(
    //                                   color: Color(0xFF8B0000),
    //                                 ),
    //                               ),
    //                               SizedBox(
    //                                 width: 3,
    //                               ),
    //                               Text(
    //                                 "${widget.dish.currency} ${widget.dish.price}",
    //                                 style: TextStyle(
    //                                     decoration: TextDecoration.lineThrough,
    //                                     fontSize: 13,
    //                                     color: Colors.black),
    //                               ),
    //                               SizedBox(
    //                                 width: 3,
    //                               ),
    //                               Text(
    //                                 '${percentageOff.toDouble().floor()}% off',
    //                                 style: TextStyle(
    //                                     fontSize: 13, color: Colors.green),
    //                               ),
    //                               SizedBox(
    //                                 width: 3,
    //                               ),
    //                             ],
    //                           ),
    //                           // SizedBox(height: 1.0),
    //                           Row(
    //                             children: [
    //                               CustomStepper(
    //                                 lowerLimit: itemsAdded,
    //                                 upperLimit: itemRemaining,
    //                                 //widget.dish.totalQuantitySold,
    //                                 iconSize: 20,
    //                                 stepValue: 1,
    //                                 value: itemsAdded,
    //                                 voidAddCallBack: () {
    //                                   // cart.addToCart(dish: widget.dish);
    //                                   _addToCart(widget.dish);
    //                                   print(
    //                                       'items added successfully ${widget.dish.productName} $itemsAdded');
    //                                 },
    //                                 voidRemoveCallBack: () {
    //                                   // (itemsAdded == 1)
    //                                   //     ? _deleteSingleItem(context)
    //                                   //     : cart.removeFromCart(dish: widget.dish);
    //
    //                                   if (itemsAdded > 1)
    //                                     cart.removeFromCart(dish: widget.dish);
    //                                   print(
    //                                       'items deleted successfully ${widget.dish.productName} $itemsAdded');
    //                                 },
    //                               ),
    //                               Spacer(),
    //                               // SizedBox(
    //                               //   width: .0,
    //                               // ),
    //                               IconButton(
    //                                 color: Colors.red,
    //                                 icon: Icon(Icons.delete_forever),
    //                                 onPressed: () => _deleteSingleItem(context),
    //                                 // cart.removeSingleDishData(widget.dish),
    //                               )
    //                             ],
    //                           ),
    //                         ],
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ],
    //     ),
    //   ),
    // );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerDishDetailScreen(
              dish: widget.dish,
              rating: 3.5,
            ),
          ),
        );
        // }
      },
      child: Container(
        margin:
            EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1),
        height: SizeConfig.blockSizeHorizontal * 35,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10), color: Colors.grey[200]),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10)),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      bottomLeft: Radius.circular(10)),
                  // color: Colors.black,
                ),
                width: SizeConfig.blockSizeHorizontal * 33,
                height: SizeConfig.blockSizeHorizontal * 35,
                // child: LargeDishThumbnailBox(
                //   key: Key('Large' + widget.dish.productName),
                //   imagePath: widget.dish.images != null &&
                //       widget.dish.images.length > 0
                //       ? widget.dish.images[0]
                //       : null,
                //   isVeg: widget.dish.foodType == 'veg' ? true : false,
                //   isNonVeg: widget.dish.foodType == 'non-veg' ? true : false,
                //   height: SizeConfig.blockSizeHorizontal * 25,
                // ),
                child: Column(
                  children: [
                    (url != '')
                        ? CachedNetworkImage(
                            key: Key(widget.dish.productName + 'hi'),
                            width: SizeConfig.blockSizeHorizontal * 33,
                            height: SizeConfig.blockSizeHorizontal * 35,
                            imageUrl: url,
                            useOldImageOnUrlChange: false,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              child: Image.asset(
                                'assets/images/loading-dish-image-customer.png',
                                fit: BoxFit.cover,
                                width: SizeConfig.blockSizeHorizontal * 33,
                                height: SizeConfig.blockSizeHorizontal * 35,
                              ),
                            ),
                            // errorWidget: (context, url, error) =>
                            //     Icon(Icons.error),
                          )
                        : Image.asset(
                            'assets/images/loading-dish-image-customer.png',
                            fit: BoxFit.cover,
                            width: SizeConfig.blockSizeHorizontal * 33,
                            height: SizeConfig.blockSizeHorizontal * 35,
                          ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(
                  vertical: SizeConfig.blockSizeVertical * 1,
                  horizontal: SizeConfig.blockSizeHorizontal * 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Row(
                        //   children: [
                        Text(
                          camelize(widget.dish.productName) ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: screenSize.width * 0.05,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87),
                        ),
                        SizedBox(height: 1.0),
                        Container(
                          child: RatingBar(
                              initialRating: 3.5,
                              allowHalfRating: true,
                              itemCount: 5,
                              itemSize: 18,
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
                              onRatingUpdate: null),
                        ),
                        SizedBox(height: 5.0),
                        Row(
                          children: [
                            Text(
                              '${widget.dish.currency}',
                              style: TextStyle(
                                fontSize: screenSize.width * 0.045,
                                color: Color(0xFF8B0000),
                              ),
                            ),
                            SizedBox(
                              width: 3,
                            ),
                            Text(
                              '${widget.dish.sellingPrice}',
                              style: TextStyle(
                                fontSize: screenSize.width * 0.045,
                                color: Color(0xFF8B0000),
                              ),
                            ),
                            SizedBox(
                              width: 3,
                            ),
                            Text(
                              "${widget.dish.currency} ${widget.dish.price}",
                              style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  fontSize: 13,
                                  color: Colors.black),
                            ),
                            SizedBox(
                              width: 3,
                            ),
                            Text(
                              '${percentageOff.toDouble().floor()}% off',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.green),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            CustomStepper(
                              lowerLimit: itemsAdded,
                              upperLimit: itemRemaining,
                              //widget.dish.totalQuantitySold,
                              iconSize: 20,
                              stepValue: 1,
                              value: itemsAdded,
                              voidAddCallBack: () {
                                // cart.addToCart(dish: widget.dish);
                                _addToCart(widget.dish);
                                print(
                                    'items added successfully ${widget.dish.productName} $itemsAdded');
                              },
                              voidRemoveCallBack: () {
                                if (itemsAdded > 1)
                                  cart.removeFromCart(dish: widget.dish);
                                print(
                                    'items deleted successfully ${widget.dish.productName} $itemsAdded');
                              },
                            ),
                            Spacer(),
                            // SizedBox(
                            //   width: .0,
                            // ),
                            IconButton(
                              color: Colors.red,
                              icon: Icon(Icons.delete_forever),
                              onPressed: () => _deleteSingleItem(context),
                              // cart.removeSingleDishData(widget.dish),
                            )
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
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
        image: DecorationImage(
            image: AssetImage('assets/images/strike_through.png'),
            fit: BoxFit.fitWidth),
      ),
    );
  }
}
