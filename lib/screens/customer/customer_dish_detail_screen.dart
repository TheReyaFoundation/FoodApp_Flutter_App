import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cricview/components/customer_image_slider.dart';

// import 'package:cricview/components/customer_pickup_time_card.dart';
// import 'package:cricview/components/large_button.dart';
// import 'package:cricview/components/order_time_left_text.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/providers/cart_data.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/components/dish_rating_icon_text.dart';
import 'customer_cart_screen.dart';
import 'package:cricview/services/review_ratings_service.dart';
import 'package:cricview/components/out_of_stock_text.dart';

import 'dart:async';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share/share.dart';
import 'package:cricview/services/provide_image.dart';

// import 'package:cricview/providers/theme_color_provider.dart';
// import 'package:cricview/screens/select_role_screen/select_role_functions.dart';
// import 'package:cricview/screens/login_screen.dart';
//
// import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';

class CustomerDishDetailScreen extends StatefulWidget {
  CustomerDishDetailScreen({@required this.dish, this.rating});

  final DishModel dish;
  final double rating;

  @override
  _CustomerDishDetailScreenState createState() =>
      _CustomerDishDetailScreenState();
}

class _CustomerDishDetailScreenState extends State<CustomerDishDetailScreen> {
  bool isRatingLoading = true;
  Map<String, dynamic> reviewData;
  bool _outOfStock = false;
  bool isBtn2 = false;
  int itemRemaining = 0;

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

  void _checkOutOfStock(DishModel dish) {
    itemRemaining = dish.servingCount - dish.totalQuantitySold;
    int _count = _getAddedItemCount(dish);
    if (_count + 1 > itemRemaining) {
      _outOfStock = true;
    }
  }

  void _addToCart(DishModel dish) {
    int itemRemainingNew = dish.servingCount - dish.totalQuantitySold;
    int _count = _getAddedItemCount(dish);
    if (_count + 1 <= itemRemainingNew) {
      // if (_canAddDish(dish)) {
      context.read<CartData>().addToCart(dish: dish);
      Toast.show('Item added to cart'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
      setState(() {
        print('Poing');
        itemRemaining--;
        if (itemRemaining == 0)
          setState(() {
            _outOfStock = true;
          });
        print(itemRemainingNew);
      });

      // } else {
      //   Toast.show(
      //       'Can\'t add to cart as the supply time is different. Please try again after purchasing the previous item'
      //           .tr(),
      //       context,
      //       duration: Toast.LENGTH_LONG);
      // }
    } else {
      Toast.show('Out of stock'.tr(), context, duration: Toast.LENGTH_LONG);
      setState(() {
        _outOfStock = true;
      });
    }
  }

  void _openMap() async {
    final availableMaps = await MapLauncher.installedMaps;

    await availableMaps.first.showMarker(
      coords: Coords(double.parse(widget.dish.pickupLocation.lat),
          double.parse(widget.dish.pickupLocation.long)),
      title: widget.dish.supplyLocation,
    );
  }

  Future<Null> saveAndShare() async {
    setState(() {
      isBtn2 = true;
    });
    var urlFile = widget.dish.images.first;
    ProvideImage provideImage = ProvideImage();
    String url = await provideImage.getImageUrl(urlFile);

    var response = await get(url);
    final documentDirectory = (await getExternalStorageDirectory()).path;
    File imgFile = new File('$documentDirectory/product.png');
    imgFile.writeAsBytesSync(response.bodyBytes);

    Share.shareFiles(
      ['$documentDirectory/product.png'],
      subject: 'Cricview App - Product: ${widget.dish.productName}',
      text:
          'Hey! Checkout the Cricview App - Product: ${widget.dish.productName} -Google Link: $kGoogleAppLink -AppStore Link-: $kAppStore',
    );

    setState(() {
      isBtn2 = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
    final percentageOff = 100 -
        (double.parse(widget.dish.sellingPrice) /
                double.parse(widget.dish.price)) *
            100;
    List<dynamic> reviews = reviewData != null ? reviewData["reviews"] : [];
    int cartItemCount = context.watch<CartData>().cartItemCount;

    // onWillPop: () {
    //   int userType = PreferenceUtils.getInt("userTypeForRole");
    //   print(userType == userTypeSeller);
    //   if (userType != userTypeBuyer && userType != userTypeSeller) {
    //     Navigator.pushReplacement(
    //       context,
    //       MaterialPageRoute(
    //           builder: (context) => LoginScreen(role: 'Buyer'),
    //           settings: RouteSettings(name: 'login_screen')),
    //     );
    //     // Navigator.pushNamed(context, SelectRoleScreen.id);
    //   } else {
    //     if (userType == userTypeBuyer) {
    //       context.read<ThemeColorProvider>().changeThemeColor('customer');
    //       customerPage(context);
    //     } else {
    //       context.read<ThemeColorProvider>().changeThemeColor('chef');
    //       chefPage(context);
    //     }
    //   }
    //   return null;
    // },
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text("Product Details"),
          actions: [
            IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.shopping_cart,
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      top: -5.0,
                      right: -5.0,
                      child: Container(
                        width: 15.0,
                        height: 15.0,
                        decoration: BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            cartItemCount.toString(),
                            style: TextStyle(
                                fontSize: 8.0,
                                fontWeight: FontWeight.w500,
                                color: kCustomerPrimaryColor),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                ],
              ),
              onPressed: () {
                Navigator.pushNamed(context, CustomerCartScreen.id);
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
                child: ListView(
              children: [
                Container(
                  height: pHeight * 0.45,
                  child: Stack(
                    children: [
                      CustomerImageSlider(
                        images: widget.dish.images.length > 0
                            ? widget.dish.images
                            : [],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            width: 50,
                            height: 50,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    '${percentageOff.floor()}%',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 18),
                                  ),
                                  Text(
                                    'Off',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            decoration: BoxDecoration(
                                // borderRadius: BoxShape.circular
                                shape: BoxShape.circle,
                                color: Color(0xFF8B0000)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Container(
                        width: pWidth,
                        child: Text(
                          camelize(widget.dish.productName) ?? '',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(height: 20.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${widget.dish.currency} ${double.parse(widget.dish.sellingPrice).toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(
                                width: 3,
                              ),
                              Text(
                                '${widget.dish.currency} ${widget.dish.price}',
                                style: TextStyle(
                                    fontSize: 16,
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey),
                              ),
                              SizedBox(
                                width: 3,
                              ),
                              Text(
                                '${percentageOff.floor()} % Off',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green),
                              ),
                              Spacer(),
                              (isBtn2)
                                  ? Container(
                                      height: 30,
                                      width: 30,
                                      child: CircularProgressIndicator(),
                                    )
                                  : IconButton(
                                      icon: Icon(Icons.share),
                                      onPressed: () => saveAndShare(),
                                    ),
                            ],
                          ),
                          SizedBox(height: 10.0),
                          Row(
                            children: [
                              DishRatingIconText(
                                  "${widget.rating.toStringAsFixed(1)}"),
                              SizedBox(
                                width: 8,
                              ),
                              if (_outOfStock) OutOfStockText(),
                              if (!_outOfStock && itemRemaining < 30)
                                Container(
                                  padding: const EdgeInsets.only(top: 5.0),
                                  child: Text('Hurray! $itemRemaining left'),
                                ),
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    'Seller:',
                    style: theme.textTheme.headline3,
                  ).tr(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "${widget.dish.sellerName}",
                    style: TextStyle(
                      fontSize: 14.0,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pickup Location:',
                        style: theme.textTheme.headline3,
                      ).tr(),
                      Row(
                        children: [
                          Container(
                            width: pWidth * 0.6,
                            child: Text(
                              widget.dish.supplyLocation,
                              style: TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: FaIcon(
                              FontAwesomeIcons.directions,
                              color: kCustomerPrimaryColor,
                            ),
                            onPressed: () {
                              _openMap();
                            },
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                // CustomerPickupTimeCard(dish: widget.dish),
                Container(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Highlights:',
                        style: theme.textTheme.headline3,
                      ).tr(),
                      Text(
                        '''${camelize(widget.dish.description)}''',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 16.0),
                      ),
                      Text('Item Color: ${camelize(widget.dish.itemColor)}'),
                      Text('Age Group: ${widget.dish.ageGroup}'),
                      Divider(
                        thickness: 3,
                        height: 40,
                      ),
                      Text(
                        reviews.length > 0 ? 'Top Reviews' : "",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      isRatingLoading
                          ? Center(
                              child: CircularProgressIndicator(),
                            )
                          : Column(
                              children: reviews.map((e) {
                                return Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Container(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width /
                                                            7,
                                                    decoration: BoxDecoration(
                                                      color: Colors.green,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons.star,
                                                          size: 14,
                                                          color: Colors.white,
                                                        ),
                                                        SizedBox(
                                                          width: 3,
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  top: 6.0),
                                                          child: Text(
                                                            "${e["rating"]}",
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                          .symmetric(
                                                      horizontal: 10.0),
                                                  child: Text(
                                                    "${e["review"]}",
                                                    style: TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.w600),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: Container(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width /
                                                    7,
                                                decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.star,
                                                      size: 14,
                                                      color: Colors.white,
                                                    ),
                                                    SizedBox(
                                                      width: 3,
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 6.0),
                                                      child: Text(
                                                        "${e["rating"]}",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child:
                                                  Text("${e["description"]}"),
                                            ),
                                            // Row(
                                            //     children: [
                                            //       Container(
                                            //         height: pHeight * 0.10,
                                            //         width: pWidth * 0.25,
                                            //         child: Image.asset('assets/images/no-dish-image-customer.png',
                                            //           fit: BoxFit.fill,
                                            //         ),),
                                            //       SizedBox(width: 10,),
                                            //       Container(
                                            //         height: pHeight * 0.10,
                                            //         width: pWidth * 0.25,
                                            //         child: Image.asset('assets/images/no-dish-image-customer.png',
                                            //           fit: BoxFit.fill,
                                            //         ),),
                                            //     ]
                                            // ),
                                            // SizedBox(height: 20,),
                                            // Text('Buyer Name',
                                            //   style: TextStyle(
                                            //     fontSize: 20,
                                            //     fontWeight: FontWeight.w600,
                                            //   ),),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Divider(
                                      thickness: 3,
                                    ),
                                  ],
                                );
                              }).toList(),
                            )
                    ],
                  ),
                ),
              ],
            )),
            Container(
              height: pHeight * 0.075,
              decoration: BoxDecoration(boxShadow: [
                new BoxShadow(
                  color: Colors.grey,
                  blurRadius: 20.0,
                ),
              ]),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      _addToCart(widget.dish);
                    },
                    child: Container(
                      width: pWidth / 2,
                      color: _outOfStock ? Colors.grey : Colors.white,
                      child: Center(
                          child: Text(
                        'ADD TO CART',
                        style: TextStyle(
                          color: _outOfStock ? Colors.white : Colors.black,
                        ),
                      )),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _addToCart(widget.dish);
                      if (!_outOfStock)
                          // || context.read<CartData>().cartItemCount > 0)
                        Navigator.pushNamed(context, CustomerCartScreen.id);
                    },
                    child: Container(
                      width: pWidth / 2,
                      color: _outOfStock
                          ? Colors.grey.shade600
                          : Colors.deepOrange,
                      child: Center(
                          child: Text(
                        'BUY NOW',
                        style: TextStyle(
                          color: _outOfStock ? Colors.white : Colors.black,
                        ),
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _checkOutOfStock(widget.dish);
    ReviewRatingHandler.getReviewsByProductId(widget.dish.productOfferingId)
        .then((value) {
      reviewData = value;
      if (this.mounted)
        setState(() {
          isRatingLoading = false;
        });
    });
  }
}
